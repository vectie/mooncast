import { common } from '@kit.AbilityKit';
import { webview } from '@kit.ArkWeb';
import { fileIo, picker } from '@kit.CoreFileKit';
import { preferences } from '@kit.ArkData';
import { url } from '@kit.ArkTS';
import workspace from 'libmooncast_workspace.so';

const BACKGROUND = '#080a0e';
const SETTINGS = 'mooncast_connection';
const SERVER = 'server_origin';
const STUDIO = '/apps/mooncast/studio';

function parseAddress(value: string, review: boolean): url.URL | undefined {
  try {
    const address = url.URL.parseURL(value.trim());
    const local = address.hostname === 'localhost' || address.hostname === '127.0.0.1';
    if (address.username || address.password || address.search || address.hash ||
        (address.protocol !== 'https:' && !(local && address.protocol === 'http:'))) {
      return undefined;
    }
    if (review) {
      return /^(?:\/apps\/mooncast)?\/client\/[A-Za-z0-9_-]+$/.test(address.pathname)
        ? address : undefined;
    }
    return address.pathname === '/' ? address : undefined;
  } catch (_) {
    return undefined;
  }
}

function sameOrigin(value: string, origin: string): boolean {
  try {
    const address = url.URL.parseURL(value);
    return !address.username && !address.password && address.origin === origin;
  } catch (_) {
    return false;
  }
}

@Entry
@Component
struct Index {
  @State entry: string = '';
  @State loaded: boolean = false;
  @State message: string = 'Connect to your Mooncast server';
  @State retry: boolean = false;
  @State editing: boolean = false;
  @State reviewLink: boolean = false;
  @State address: string = '';
  @State addressError: string = '';
  @State fullScreen: boolean = false;
  @State placement: number[] = [];
  private allowedOrigin: string = '';
  private mounted: boolean = false;
  private failed: boolean = false;
  private resetHistory: boolean = false;
  private viewportWidth: number = 0;
  private viewportHeight: number = 0;
  private browser: webview.WebviewController = new webview.WebviewController();
  private downloads: webview.WebDownloadDelegate = new webview.WebDownloadDelegate();
  private settings?: preferences.Preferences;
  private surface?: object;
  private fullScreenExit?: FullScreenExitHandler;

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  aboutToAppear(): void {
    const context = this.context();
    try {
      this.surface = workspace.create(context.resourceManager.getRawFileContentSync('NotoSans.ttf'));
      this.settings = preferences.getPreferencesSync(context, { name: SETTINGS });
      const saved = this.settings.getSync(SERVER, '') as string;
      const parsed = parseAddress(saved, false);
      if (parsed) this.open(parsed.origin + STUDIO, parsed.origin);
    } catch (_) {
      this.message = 'Could not initialize Mooncast.';
    }
    this.downloads.onBeforeDownload((item: webview.WebDownloadItem) => {
      if (!sameOrigin(item.getUrl(), this.allowedOrigin)) {
        item.cancel();
        return;
      }
      const name = item.getSuggestedFileName().replace(/[\\/\u0000-\u001F]/g, '_').slice(0, 110);
      const file = name.length && name !== '.' && name !== '..' ? name : 'Mooncast export';
      item.start(context.cacheDir + '/export-' + Date.now().toString() + '-' + file);
    });
    this.downloads.onDownloadFinish((item: webview.WebDownloadItem) => {
      this.saveExport(item);
    });
    this.downloads.onDownloadFailed((item: webview.WebDownloadItem) => {
      this.removeDownload(item.getFullPath());
      this.getUIContext().getPromptAction().showToast({ message: 'Could not save this export.' });
    });
  }

  private removeDownload(path: string): void {
    if (path.startsWith(this.context().cacheDir + '/export-')) {
      fileIo.unlink(path).catch(() => {});
    }
  }

  private async saveExport(item: webview.WebDownloadItem): Promise<void> {
    const path = item.getFullPath();
    if (!path.startsWith(this.context().cacheDir + '/export-')) return;
    try {
      const options = new picker.DocumentSaveOptions();
      options.newFileNames = [item.getSuggestedFileName().replace(/[\\/\u0000-\u001F]/g, '_')];
      const chosen = await new picker.DocumentViewPicker(this.context()).save(options);
      if (!chosen.length) return;
      const file = await fileIo.open(chosen[0], fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC);
      try {
        await fileIo.copyFile(path, file.fd);
      } finally {
        await fileIo.close(file);
      }
      this.getUIContext().getPromptAction().showToast({ message: 'Export saved.' });
    } catch (_) {
      this.getUIContext().getPromptAction().showToast({ message: 'Could not save this export.' });
    } finally {
      this.removeDownload(path);
    }
  }

  private layout(): void {
    if (this.surface && this.viewportWidth > 0 && this.viewportHeight > 0) {
      this.placement = workspace.bounds(this.surface, this.viewportWidth, this.viewportHeight, this.loaded);
    }
  }

  private open(value: string, origin: string): void {
    this.resetHistory = this.allowedOrigin.length > 0 && origin !== this.allowedOrigin;
    this.allowedOrigin = origin;
    this.entry = value;
    this.loaded = false;
    this.failed = false;
    this.retry = false;
    this.message = 'Opening Mooncast…';
    this.layout();
    if (this.mounted) this.browser.loadUrl(value);
  }

  private askAddress(review: boolean): void {
    this.reviewLink = review;
    this.addressError = '';
    this.address = review ? '' : (this.settings?.getSync(SERVER, '') as string ?? '');
    this.editing = true;
  }

  private submitAddress(): void {
    const next = parseAddress(this.address, this.reviewLink);
    if (!next) {
      this.addressError = this.reviewLink ? 'Enter the complete Mooncast Client Review link.'
        : 'Enter an HTTPS server address.';
      return;
    }
    if (!this.reviewLink && this.settings) {
      this.settings.putSync(SERVER, next.origin);
      this.settings.flush().catch(() => {});
    }
    this.editing = false;
    this.address = '';
    this.open(this.reviewLink ? next.href : next.origin + STUDIO, next.origin);
  }

  private navigation(request: WebResourceRequest): boolean {
    const target = request.getRequestUrl();
    if (sameOrigin(target, this.allowedOrigin)) return false;
    if (request.isMainFrame() && request.isRequestGesture() && target.startsWith('https://')) {
      this.context().openLink(target, { appLinkingOnly: false }).catch(() => {
        this.getUIContext().getPromptAction().showToast({ message: 'Could not open this link.' });
      });
    }
    return true;
  }

  private connectionFailed(): void {
    this.failed = true;
    this.loaded = false;
    this.retry = true;
    this.message = 'Could not open Mooncast. Check the server address and connection.';
    this.layout();
  }

  private reload(): void {
    if (this.loaded) this.browser.refresh();
    else if (this.entry.length) this.open(this.entry, this.allowedOrigin);
    else this.askAddress(false);
  }

  onBackPress(): boolean {
    if (this.fullScreenExit) {
      this.fullScreenExit.exitFullScreen();
      return true;
    }
    if (this.editing) {
      this.editing = false;
      return true;
    }
    if (this.loaded && this.browser.accessBackward()) {
      this.browser.backward();
      return true;
    }
    return false;
  }

  @Builder
  private connectionSettings() {
    Column({ space: 10 }) {
      Text(this.reviewLink ? 'Open Client Review link' : 'Mooncast server')
        .fontSize(19).fontColor('#f4f6f8')
      TextInput({
        text: this.address,
        placeholder: this.reviewLink ? 'https://mooncast.example.com/client/…' : 'https://mooncast.example.com'
      })
        .type(InputType.URL)
        .onChange((value: string) => this.address = value)
      if (this.addressError.length) {
        Text(this.addressError).fontColor('#ffa7a7')
      }
      Row({ space: 10 }) {
        Button('Cancel').onClick(() => this.editing = false)
        Button(this.reviewLink ? 'Open link' : 'Connect').onClick(() => this.submitAddress())
      }
    }
    .padding(24).width('100%').backgroundColor(BACKGROUND)
  }

  build() {
    Column() {
      if (!this.fullScreen && this.loaded) {
        Row() {
          Button('Back').onClick(() => { this.onBackPress(); })
          Blank()
          Button('Mooncast').bindMenu([
            { value: 'Change server', action: () => this.askAddress(false) },
            { value: 'Open Client Review link', action: () => this.askAddress(true) },
            { value: 'Reload', action: () => this.reload() }
          ])
        }
        .width('100%').height(48).padding({ left: 8, right: 8 })
      }
      Stack({ alignContent: Alignment.Center }) {
        if (this.entry.length) {
          Web({ src: this.entry, controller: this.browser })
            .javaScriptAccess(true)
            .domStorageAccess(true)
            .fileAccess(false)
            .mixedMode(MixedMode.None)
            .multiWindowAccess(false)
            .width(!this.fullScreen && this.placement.length ? this.placement[2] : '100%')
            .height(!this.fullScreen && this.placement.length ? this.placement[3] : '100%')
            .offset({ x: this.placement[0] ?? 0, y: this.placement[1] ?? 0 })
            .opacity(this.loaded && !this.editing ? 1 : 0)
            .onControllerAttached(() => {
              this.mounted = true;
              this.browser.setDownloadDelegate(this.downloads);
            })
            .onOverrideUrlLoading((request: WebResourceRequest) => this.navigation(request))
            .onPageBegin(() => { this.failed = false; })
            .onPageEnd((event) => {
              if (event && !this.failed && sameOrigin(event.url, this.allowedOrigin)) {
                if (this.resetHistory) {
                  this.browser.clearHistory();
                  this.resetHistory = false;
                }
                this.loaded = true;
                this.layout();
              }
            })
            .onErrorReceive((event) => {
              if (event?.request.isMainFrame()) this.connectionFailed();
            })
            .onHttpErrorReceive((event) => {
              if (event?.request.isMainFrame() && event.response.getResponseCode() >= 500) {
                this.connectionFailed();
              }
            })
            .onRenderExited(() => this.connectionFailed())
            .onFullScreenEnter((event) => {
              this.fullScreen = true;
              this.fullScreenExit = event.handler;
            })
            .onFullScreenExit(() => {
              this.fullScreen = false;
              this.fullScreenExit = undefined;
            })
        }
        if (this.editing) {
          this.connectionSettings()
        } else if (!this.loaded) {
          Column({ space: 10 }) {
            Text(this.message).fontSize(17).fontColor('#f4f6f8').textAlign(TextAlign.Center)
            if (this.retry) Button('Retry').onClick(() => this.reload())
            Button(this.entry.length ? 'Change server' : 'Connect').onClick(() => this.askAddress(false))
            Button('Open Client Review link').onClick(() => this.askAddress(true))
          }.padding(24)
        }
      }
      .layoutWeight(1)
      .width('100%')
      .onAreaChange((previous: Area, next: Area) => {
        const width = Number(next.width);
        const height = Number(next.height);
        if (width !== this.viewportWidth || height !== this.viewportHeight) {
          this.viewportWidth = width;
          this.viewportHeight = height;
          this.layout();
        }
      })
    }
    .width('100%').height('100%').backgroundColor(BACKGROUND)
  }
}
