#include "raster_host.h"

#include <android/asset_manager_jni.h>
#include <android/bitmap.h>
#include <jni.h>
#include <moonbit.h>

#include <memory>

extern "C" {
void mooncast_timeline_close(uint64_t);
void mooncast_timeline_peaks(uint64_t, moonbit_bytes_t);
void mooncast_timeline_seek(uint64_t, double);
}

namespace {

struct Timeline {
  Timeline(JNIEnv* env, jweak view, jmethodID invalidate)
      : env(env), view(view), invalidate(invalidate) {}

  ~Timeline() {
    if (raster) {
      mooncast_timeline_close(raster->session_id());
      raster.reset();
    }
    env->DeleteWeakGlobalRef(view);
  }

  static void request_frame(void* context) {
    auto& timeline = *static_cast<Timeline*>(context);
    if (jobject view = timeline.env->NewLocalRef(timeline.view)) {
      timeline.env->CallVoidMethod(view, timeline.invalidate);
      timeline.env->DeleteLocalRef(view);
    }
  }

  JNIEnv* env;
  jweak view;
  jmethodID invalidate;
  std::unique_ptr<loppia::RasterHost> raster;
};

}  // namespace

extern "C" JNIEXPORT jlong JNICALL
Java_dev_vectie_mooncast_TimelineView_open(JNIEnv* env, jclass, jobject assets, jobject view) {
  auto* manager = AAssetManager_fromJava(env, assets);
  if (!manager) {
    return 0;
  }
  std::unique_ptr<AAsset, decltype(&AAsset_close)> font(
      AAssetManager_open(manager, "NotoSans.ttf", AASSET_MODE_BUFFER), AAsset_close);
  if (!font) {
    return 0;
  }

  jclass view_class = env->GetObjectClass(view);
  if (!view_class) {
    return 0;
  }
  jmethodID invalidate = env->GetMethodID(view_class, "invalidate", "()V");
  env->DeleteLocalRef(view_class);
  if (!invalidate) {
    return 0;
  }
  jweak target = env->NewWeakGlobalRef(view);
  if (!target) {
    return 0;
  }
  auto timeline = std::make_unique<Timeline>(env, target, invalidate);
  timeline->raster = std::make_unique<loppia::RasterHost>(
      AAsset_getBuffer(font.get()), AAsset_getLength(font.get()), Timeline::request_frame, timeline.get());
  return timeline->raster->ready() ? reinterpret_cast<jlong>(timeline.release()) : 0;
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_TimelineView_close(JNIEnv*, jclass, jlong handle) {
  delete reinterpret_cast<Timeline*>(handle);
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_TimelineView_peaks(JNIEnv* env, jclass, jlong handle, jbyteArray values) {
  auto* timeline = reinterpret_cast<Timeline*>(handle);
  if (!timeline || !values) {
    return;
  }
  const auto size = env->GetArrayLength(values);
  if (size > 360) {
    return;
  }
  auto bytes = moonbit_make_bytes(size, 0);
  env->GetByteArrayRegion(values, 0, size, reinterpret_cast<jbyte*>(bytes));
  if (env->ExceptionCheck()) {
    moonbit_decref(bytes);
    return;
  }
  mooncast_timeline_peaks(timeline->raster->session_id(), bytes);
}

extern "C" JNIEXPORT void JNICALL
Java_dev_vectie_mooncast_TimelineView_seek(JNIEnv*, jclass, jlong handle, jdouble progress) {
  auto* timeline = reinterpret_cast<Timeline*>(handle);
  if (timeline) {
    mooncast_timeline_seek(timeline->raster->session_id(), progress);
  }
}

extern "C" JNIEXPORT jboolean JNICALL
Java_dev_vectie_mooncast_TimelineView_paint(JNIEnv* env, jclass, jlong handle, jobject bitmap) {
  auto* timeline = reinterpret_cast<Timeline*>(handle);
  AndroidBitmapInfo info{};
  void* pixels = nullptr;
  if (!timeline || AndroidBitmap_getInfo(env, bitmap, &info) != ANDROID_BITMAP_RESULT_SUCCESS ||
      info.format != ANDROID_BITMAP_FORMAT_RGBA_8888 ||
      AndroidBitmap_lockPixels(env, bitmap, &pixels) != ANDROID_BITMAP_RESULT_SUCCESS) {
    return JNI_FALSE;
  }
  const bool painted = timeline->raster->paint({pixels, static_cast<int>(info.width),
                                                static_cast<int>(info.height), info.stride}, 1.0);
  const int unlocked = AndroidBitmap_unlockPixels(env, bitmap);
  return painted && unlocked == ANDROID_BITMAP_RESULT_SUCCESS ? JNI_TRUE : JNI_FALSE;
}
