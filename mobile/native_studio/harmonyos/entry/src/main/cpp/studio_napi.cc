#include "studio_surface.h"

#include <napi/native_api.h>

#include <cmath>
#include <memory>

namespace {
using StudioSurface = mooncast::StudioSurface;

napi_value open(napi_env env, napi_callback_info info) {
  size_t count = 1;
  napi_value font;
  napi_typedarray_type type;
  size_t length;
  void* bytes;
  if (napi_get_cb_info(env, info, &count, &font, nullptr, nullptr) != napi_ok || count != 1 ||
      napi_get_typedarray_info(env, font, &type, &length, &bytes, nullptr, nullptr) != napi_ok ||
      type != napi_uint8_array) {
    napi_throw_type_error(env, nullptr, "Pass a font Uint8Array.");
    return nullptr;
  }
  auto surface = std::make_unique<StudioSurface>(bytes, length, nullptr, nullptr);
  if (!surface->raster.ready()) {
    napi_throw_error(env, nullptr, "Could not initialize Loppia.");
    return nullptr;
  }
  napi_value handle;
  if (napi_create_object(env, &handle) != napi_ok ||
      napi_wrap(env, handle, surface.get(), [](napi_env, void* data, void*) {
        delete static_cast<StudioSurface*>(data);
      }, nullptr, nullptr) != napi_ok) return nullptr;
  surface.release();
  return handle;
}

template <size_t N>
StudioSurface* arguments(napi_env env, napi_callback_info info, napi_value (&values)[N]) {
  size_t count = N;
  void* result = nullptr;
  if (napi_get_cb_info(env, info, &count, values, nullptr, nullptr) == napi_ok && count == N &&
      napi_unwrap(env, values[0], &result) == napi_ok && result) return static_cast<StudioSurface*>(result);
  napi_throw_type_error(env, nullptr, "Pass the Studio surface and its arguments.");
  return nullptr;
}

napi_value paint(napi_env env, napi_callback_info info) {
  napi_value args[4];
  auto* surface = arguments(env, info, args);
  int32_t width, height;
  double scale;
  if (!surface ||
      napi_get_value_int32(env, args[1], &width) != napi_ok ||
      napi_get_value_int32(env, args[2], &height) != napi_ok ||
      napi_get_value_double(env, args[3], &scale) != napi_ok ||
      width <= 0 || width > 4096 || height <= 0 || height > 4096 || !std::isfinite(scale) || scale <= 0) return nullptr;
  const size_t stride = static_cast<size_t>(width) * 4;
  napi_value result;
  void* pixels;
  if (napi_create_arraybuffer(env, stride * height, &pixels, &result) != napi_ok) return nullptr;
  if (!surface->raster.paint({pixels, width, height, stride}, scale)) {
    napi_throw_error(env, nullptr, "Could not draw the Studio frame.");
    return nullptr;
  }
  return result;
}

napi_value next(napi_env env, napi_callback_info info) {
  napi_value args[1];
  auto* surface = arguments(env, info, args);
  if (!surface) return nullptr;
  const auto command = surface->next();
  napi_value result;
  return napi_create_string_utf8(env, command.data(), command.size(), &result) == napi_ok ? result : nullptr;
}

napi_value send(napi_env env, napi_callback_info info) {
  napi_value args[2];
  auto* surface = arguments(env, info, args);
  size_t size;
  if (!surface || napi_get_value_string_utf8(env, args[1], nullptr, 0, &size) != napi_ok ||
      size >= 32 * 1024 * 1024) return nullptr;
  std::string packet(size + 1, '\0');
  if (napi_get_value_string_utf8(env, args[1], packet.data(), packet.size(), &size) == napi_ok) {
    surface->send(std::string_view(packet.data(), size));
  }
  return nullptr;
}

napi_value tap(napi_env env, napi_callback_info info) {
  napi_value args[3];
  auto* surface = arguments(env, info, args);
  double x, y;
  if (surface && napi_get_value_double(env, args[1], &x) == napi_ok &&
      napi_get_value_double(env, args[2], &y) == napi_ok) surface->raster.tap(x, y);
  return nullptr;
}

napi_value scroll(napi_env env, napi_callback_info info) {
  napi_value args[2];
  auto* surface = arguments(env, info, args);
  double y;
  if (surface && napi_get_value_double(env, args[1], &y) == napi_ok) surface->raster.scroll(0, y);
  return nullptr;
}

napi_value initialize(napi_env env, napi_value exports) {
  napi_property_descriptor functions[] = {
      {"open", nullptr, open, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"paint", nullptr, paint, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"next", nullptr, next, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"send", nullptr, send, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"tap", nullptr, tap, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"scroll", nullptr, scroll, nullptr, nullptr, nullptr, napi_default, nullptr},
  };
  napi_define_properties(env, exports, sizeof(functions) / sizeof(functions[0]), functions);
  return exports;
}

napi_module module = {.nm_version = 1, .nm_register_func = initialize, .nm_modname = "mooncast_native"};
}  // namespace

extern "C" __attribute__((constructor)) void RegisterMooncastNativeStudio() {
  napi_module_register(&module);
}
