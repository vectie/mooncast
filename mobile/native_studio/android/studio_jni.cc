#include "studio_surface.h"

#include <android/asset_manager_jni.h>
#include <android/bitmap.h>
#include <jni.h>

#include <memory>

namespace {
struct AndroidStudio {
  JNIEnv* env;
  jweak target;
  jmethodID redraw;
  std::unique_ptr<mooncast::StudioSurface> surface;

  ~AndroidStudio() {
    env->DeleteWeakGlobalRef(target);
  }

  static void update(void* context) {
    auto& app = *static_cast<AndroidStudio*>(context);
    if (auto view = app.env->NewLocalRef(app.target)) {
      app.env->CallVoidMethod(view, app.redraw);
      app.env->DeleteLocalRef(view);
    }
  }
};
}

extern "C" JNIEXPORT jlong JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_open(JNIEnv* env, jclass, jobject assets, jobject view) {
  auto* manager = AAssetManager_fromJava(env, assets);
  if (!manager) return 0;
  std::unique_ptr<AAsset, decltype(&AAsset_close)> font(
      AAssetManager_open(manager, "NotoSans.ttf", AASSET_MODE_BUFFER), AAsset_close);
  if (!font) return 0;
  auto type = env->GetObjectClass(view);
  auto redraw = env->GetMethodID(type, "requestFrame", "()V");
  env->DeleteLocalRef(type);
  if (!redraw) return 0;
  auto app = std::unique_ptr<AndroidStudio>(new AndroidStudio{env, env->NewWeakGlobalRef(view), redraw, {}});
  app->surface = std::make_unique<mooncast::StudioSurface>(
      AAsset_getBuffer(font.get()), AAsset_getLength(font.get()), AndroidStudio::update, app.get());
  return app->surface->raster.ready() ? reinterpret_cast<jlong>(app.release()) : 0;
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_close(JNIEnv*, jclass, jlong handle) {
  delete reinterpret_cast<AndroidStudio*>(handle);
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_message(JNIEnv* env, jclass, jlong handle, jbyteArray message) {
  auto& app = *reinterpret_cast<AndroidStudio*>(handle);
  const auto length = env->GetArrayLength(message);
  auto* data = env->GetByteArrayElements(message, nullptr);
  if (data) {
    app.surface->send(std::string_view(reinterpret_cast<char*>(data), length));
    env->ReleaseByteArrayElements(message, data, JNI_ABORT);
  }
}

extern "C" JNIEXPORT jbyteArray JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_next(JNIEnv* env, jclass, jlong handle) {
  auto& app = *reinterpret_cast<AndroidStudio*>(handle);
  auto result = app.surface->next();
  if (result.empty()) return nullptr;
  const auto length = static_cast<jsize>(result.size());
  auto bytes = env->NewByteArray(length);
  if (bytes) env->SetByteArrayRegion(bytes, 0, length, reinterpret_cast<const jbyte*>(result.data()));
  return bytes;
}

extern "C" JNIEXPORT jboolean JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_paint(JNIEnv* env, jclass, jlong handle, jobject bitmap, jfloat scale) {
  auto& app = *reinterpret_cast<AndroidStudio*>(handle);
  AndroidBitmapInfo info{};
  void* pixels = nullptr;
  if (AndroidBitmap_getInfo(env, bitmap, &info) != ANDROID_BITMAP_RESULT_SUCCESS ||
      info.format != ANDROID_BITMAP_FORMAT_RGBA_8888 ||
      AndroidBitmap_lockPixels(env, bitmap, &pixels) != ANDROID_BITMAP_RESULT_SUCCESS) return JNI_FALSE;
  const bool painted = app.surface->raster.paint(
      {pixels, static_cast<int>(info.width), static_cast<int>(info.height), info.stride}, scale);
  const auto unlocked = AndroidBitmap_unlockPixels(env, bitmap);
  return painted && unlocked == ANDROID_BITMAP_RESULT_SUCCESS;
}

extern "C" JNIEXPORT jboolean JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_tap(JNIEnv*, jclass, jlong handle, jfloat x, jfloat y) {
  return reinterpret_cast<AndroidStudio*>(handle)->surface->raster.tap(x, y);
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_nativestudio_StudioView_scroll(JNIEnv*, jclass, jlong handle, jfloat x, jfloat y) {
  reinterpret_cast<AndroidStudio*>(handle)->surface->raster.scroll(x, y);
}
