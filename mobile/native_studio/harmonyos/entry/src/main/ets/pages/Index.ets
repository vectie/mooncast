import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { url, util } from '@kit.ArkTS';
import { image } from '@kit.ImageKit';
import { http } from '@kit.NetworkKit';
import studio from 'libmooncast_native.so';

interface Effect {
  effect: string;
  id?: number;
  method?: string;
  path?: string;
  body?: Object;
  field?: string;
  label?: string;
  value?: string;
  timeout_seconds?: number;
}

interface Message {
  event: string;
  client?: string;
  field?: string;
  value?: string;
  id?: number;
  status?: number;
  body?: Object;
}

function serverAddress(text: string): string {
  try {
    const value = url.URL.parseURL(text.trim());
    const local = value.hostname === 'localhost' || value.hostname === '127.0.0.1';
    if (!value.username && !value.password && !value.search && !value.hash && value.pathname === '/' &&
        (value.protocol === 'https:' || (local && value.protocol === 'http:'))) return value.origin;
  } catch (_) {
  }
  return '';
}

@Entry
@Component
struct Index {
  @State frame: image.PixelMap | undefined = undefined;
  @State inputField: string = '';
  @State inputTitle: string = '';
  @State inputValue: string = '';
  @State inputError: string = '';
  @State media: string = '';
  private handle?: object;
  private settings?: preferences.Preferences;
  private origin: string = '';
  private client: string = util.generateRandomUUID();
  private viewportWidth: number = 0;
  private viewportHeight: number = 0;
  private lastPan: number = 0;

  aboutToAppear(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.handle = studio.open(context.resourceManager.getRawFileContentSync('NotoSans.ttf'));
    this.settings = preferences.getPreferencesSync(context, { name: 'mooncast_native' });
    const saved = serverAddress(this.settings.getSync('server_origin', '') as string);
    if (saved.length) this.connect(saved);
  }

  private connect(address: string): void {
    this.origin = address;
    if (this.settings) {
      this.settings.putSync('server_origin', address);
      this.settings.flush().catch(() => {});
    }
    this.post({ event: 'connect', client: this.client });
  }

  aboutToDisappear(): void {
    this.handle = undefined;
  }

  private redraw(): void {
    if (!this.handle || this.viewportWidth <= 0 || this.viewportHeight <= 0) return;
    const scale = this.getUIContext().vp2px(1);
    const width = Math.round(this.viewportWidth * scale);
    const height = Math.round(this.viewportHeight * scale);
    const buffer: ArrayBuffer = studio.paint(this.handle, width, height, scale) as ArrayBuffer;
    this.frame = image.createPixelMapSync(buffer, {
      editable: false,
      srcPixelFormat: image.PixelMapFormat.RGBA_8888,
      pixelFormat: image.PixelMapFormat.RGBA_8888,
      size: { width: width, height: height }
    });
  }

  private post(message: Message): void {
    if (!this.handle) return;
    studio.send(this.handle, JSON.stringify(message));
    this.afterInput();
  }

  private afterInput(): void {
    if (!this.handle) return;
    this.redraw();
    let packet: string = studio.next(this.handle) as string;
    while (packet.length) {
      const effect = JSON.parse(packet) as Effect;
      if (effect.effect === 'edit') {
        this.inputField = effect.field ?? '';
        this.inputTitle = effect.label ?? '';
        this.inputValue = this.inputField === 'server' ? this.origin : effect.value ?? '';
        this.inputError = '';
      } else if (effect.effect === 'http') {
        this.request(effect);
      } else if (effect.effect === 'media' && effect.path?.startsWith('/api/')) {
        this.media = this.origin + effect.path;
      }
      packet = studio.next(this.handle) as string;
    }
  }

  private async request(effect: Effect): Promise<void> {
    const path = effect.path ?? '';
    const origin = this.origin;
    const request = http.createHttp();
    const result: Message = { event: 'reply', id: effect.id, status: 0 };
    try {
      if (!path.startsWith('/api/') || origin.length === 0 ||
          (effect.method !== 'POST' && effect.method !== 'GET')) return;
      const options: http.HttpRequestOptions = {
        method: effect.method === 'POST' ? http.RequestMethod.POST : http.RequestMethod.GET,
        header: { 'Accept': 'application/json', 'Content-Type': 'application/json' },
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 12000,
        readTimeout: (effect.timeout_seconds ?? 24) * 1000,
        maxLimit: 24 * 1024 * 1024,
        usingCache: false
      };
      if (effect.method === 'POST') options.extraData = JSON.stringify(effect.body);
      const response = await request.request(origin + path, options);
      result.status = response.responseCode;
      result.body = JSON.parse(response.result.toString()) as Object;
    } catch (_) {
      result.status = 0;
    } finally {
      request.destroy();
      this.post(result);
    }
  }

  private acceptInput(): void {
    if (this.inputField === 'server') {
      const address = serverAddress(this.inputValue);
      if (!address.length) {
        this.inputError = 'Enter an HTTPS server address.';
        return;
      }
      this.inputField = '';
      this.connect(address);
    } else {
      const message: Message = { event: 'edit', field: this.inputField, value: this.inputValue };
      this.inputField = '';
      this.post(message);
    }
    this.inputValue = '';
  }

  onBackPress(): boolean {
    if (this.media.length) this.media = '';
    else if (this.inputField.length) this.inputField = '';
    else this.post({ event: 'back' });
    return true;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Image(this.frame)
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Fill)
        .draggable(false)
        .onAreaChange((previous: Area, next: Area) => {
          this.viewportWidth = Number(next.width);
          this.viewportHeight = Number(next.height);
          this.afterInput();
        })
        .gesture(GestureGroup(GestureMode.Exclusive,
          PanGesture({ direction: PanDirection.Vertical })
            .onActionStart(() => { this.lastPan = 0; })
            .onActionUpdate((event) => {
              if (!this.handle || !event) return;
              studio.scroll(this.handle, this.lastPan - event.offsetY);
              this.lastPan = event.offsetY;
              this.afterInput();
            }),
          TapGesture().onAction((event) => {
            if (!this.handle || !event || !event.fingerList.length) return;
            const point = event.fingerList[0];
            studio.tap(this.handle, point.localX, point.localY);
            this.afterInput();
          })
        ))
      if (this.inputField.length) {
        Column({ space: 12 }) {
          Text(this.inputTitle).fontSize(18).fontColor('#F4F6F8')
          if (['annotation', 'objective', 'artifact-content', 'artifact-note', 'decision-note'].includes(this.inputField)) {
            TextArea({ text: this.inputValue, placeholder: this.inputTitle })
              .height(160)
              .fontColor('#F4F6F8')
              .placeholderColor('#B1B8C2')
              .backgroundColor('#1B2028')
              .onChange((value: string) => this.inputValue = value)
          } else {
            TextInput({ text: this.inputValue, placeholder: this.inputTitle })
              .fontColor('#F4F6F8')
              .placeholderColor('#B1B8C2')
              .backgroundColor('#1B2028')
              .onChange((value: string) => this.inputValue = value)
          }
          if (this.inputError.length) {
            Text(this.inputError).fontColor('#FF9EAA')
          }
          Row({ space: 10 }) {
            Button('Cancel').onClick(() => this.inputField = '')
            Button(this.inputField === 'server' ? 'Connect' : 'Done').onClick(() => this.acceptInput())
          }
        }
        .padding(18).width('92%').backgroundColor('#11151B').borderRadius(12)
      }
      if (this.media.length) {
        Column() {
          Button('Close player').onClick(() => this.media = '')
          Video({ src: this.media })
            .autoPlay(true)
            .controls(true)
            .objectFit(ImageFit.Contain)
            .width('100%')
            .layoutWeight(1)
        }.width('100%').height('100%').backgroundColor('#080A0E')
      }
    }
    .width('100%').height('100%').backgroundColor('#080A0E')
  }
}
