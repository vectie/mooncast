#include "raster_host.h"

#include <android/asset_manager_jni.h>
#include <android/bitmap.h>
#include <jni.h>

#include <memory>

extern "C" {
void mooncast_workspace_visible(uint64_t, int32_t);
void mooncast_workspace_close(uint64_t);
}

namespace {

struct Workspace {
  Workspace(JNIEnv* env, jweak view, jmethodID update)
      : env(env), view(view), update(update) {}

  ~Workspace() {
    if (raster) {
      mooncast_workspace_close(raster->session_id());
      raster.reset();
    }
    env->DeleteWeakGlobalRef(view);
  }

  static void request_frame(void* context) {
    auto& workspace = *static_cast<Workspace*>(context);
    if (jobject view = workspace.env->NewLocalRef(workspace.view)) {
      workspace.env->CallVoidMethod(view, workspace.update);
      workspace.env->DeleteLocalRef(view);
    }
  }

  JNIEnv* env;
  jweak view;
  jmethodID update;
  std::unique_ptr<loppia::RasterHost> raster;
};

}  // namespace

extern "C" JNIEXPORT jlong JNICALL
Java_dev_vectie_mooncast_studio_WorkspaceView_open(JNIEnv* env, jclass, jobject assets, jobject view) {
  auto* manager = AAssetManager_fromJava(env, assets);
  if (!manager) return 0;
  std::unique_ptr<AAsset, decltype(&AAsset_close)> font(
      AAssetManager_open(manager, "NotoSans.ttf", AASSET_MODE_BUFFER), AAsset_close);
  if (!font) return 0;

  jclass type = env->GetObjectClass(view);
  if (!type) return 0;
  jmethodID update = env->GetMethodID(type, "requestFrame", "()V");
  env->DeleteLocalRef(type);
  if (!update) return 0;
  jweak target = env->NewWeakGlobalRef(view);
  if (!target) return 0;

  auto workspace = std::make_unique<Workspace>(env, target, update);
  workspace->raster = std::make_unique<loppia::RasterHost>(
      AAsset_getBuffer(font.get()), AAsset_getLength(font.get()), Workspace::request_frame, workspace.get());
  return workspace->raster->ready() ? reinterpret_cast<jlong>(workspace.release()) : 0;
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_studio_WorkspaceView_close(JNIEnv*, jclass, jlong handle) {
  delete reinterpret_cast<Workspace*>(handle);
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_studio_WorkspaceView_visible(JNIEnv*, jclass, jlong handle, jboolean value) {
  if (auto* workspace = reinterpret_cast<Workspace*>(handle)) {
    mooncast_workspace_visible(workspace->raster->session_id(), value ? 1 : 0);
  }
}

extern "C" JNIEXPORT jfloatArray JNICALL
Java_dev_vectie_mooncast_studio_WorkspaceView_bounds(JNIEnv* env, jclass, jlong handle, jfloat width, jfloat height) {
  auto* workspace = reinterpret_cast<Workspace*>(handle);
  if (!workspace) return nullptr;
  const auto rectangle = workspace->raster->hosted_bounds(width, height);
  if (!rectangle) return nullptr;
  const jfloat data[] = {static_cast<jfloat>(rectangle->x), static_cast<jfloat>(rectangle->y),
                         static_cast<jfloat>(rectangle->width), static_cast<jfloat>(rectangle->height)};
  auto result = env->NewFloatArray(4);
  if (result) env->SetFloatArrayRegion(result, 0, 4, data);
  return result;
}

extern "C" JNIEXPORT jboolean JNICALL
Java_dev_vectie_mooncast_studio_WorkspaceView_paint(JNIEnv* env, jclass, jlong handle, jobject bitmap) {
  auto* workspace = reinterpret_cast<Workspace*>(handle);
  AndroidBitmapInfo info{};
  void* pixels = nullptr;
  if (!workspace || AndroidBitmap_getInfo(env, bitmap, &info) != ANDROID_BITMAP_RESULT_SUCCESS ||
      info.format != ANDROID_BITMAP_FORMAT_RGBA_8888 ||
      AndroidBitmap_lockPixels(env, bitmap, &pixels) != ANDROID_BITMAP_RESULT_SUCCESS) return JNI_FALSE;

  const bool painted = workspace->raster->paint({pixels, static_cast<int>(info.width),
                                                 static_cast<int>(info.height), info.stride}, 1.0);
  const int unlocked = AndroidBitmap_unlockPixels(env, bitmap);
  return painted && unlocked == ANDROID_BITMAP_RESULT_SUCCESS ? JNI_TRUE : JNI_FALSE;
}
