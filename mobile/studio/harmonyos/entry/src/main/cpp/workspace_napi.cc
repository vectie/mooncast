#include "raster_host.h"

#include <napi/native_api.h>

#include <memory>

extern "C" void mooncast_workspace_visible(uint64_t session, int32_t visible);

namespace {
struct Surface {
  loppia::RasterHost host;
  bool shown = false;

  Surface(const void* font, std::size_t length) : host(font, length) {}
};

napi_value create(napi_env env, napi_callback_info info) {
  size_t argc = 1;
  napi_value font;
  napi_valuetype value_type;
  napi_typedarray_type array_type;
  size_t length;
  void* bytes;
  if (napi_get_cb_info(env, info, &argc, &font, nullptr, nullptr) != napi_ok || argc != 1 ||
      napi_typeof(env, font, &value_type) != napi_ok || value_type != napi_object ||
      napi_get_typedarray_info(env, font, &array_type, &length, &bytes, nullptr, nullptr) != napi_ok ||
      array_type != napi_uint8_array) {
    napi_throw_type_error(env, nullptr, "Pass the font as a Uint8Array.");
    return nullptr;
  }
  auto surface = std::make_unique<Surface>(bytes, length);
  if (!surface->host.ready()) {
    napi_throw_error(env, nullptr, "Could not open the Loppia workspace.");
    return nullptr;
  }
  napi_value handle;
  if (napi_create_object(env, &handle) != napi_ok ||
      napi_wrap(env, handle, surface.get(), [](napi_env, void* data, void*) {
        delete static_cast<Surface*>(data);
      }, nullptr, nullptr) != napi_ok) {
    napi_throw_error(env, nullptr, "Could not retain the Loppia workspace.");
    return nullptr;
  }
  surface.release();
  return handle;
}

napi_value bounds(napi_env env, napi_callback_info info) {
  size_t argc = 4;
  napi_value args[4];
  Surface* surface = nullptr;
  double width;
  double height;
  bool shown;
  if (napi_get_cb_info(env, info, &argc, args, nullptr, nullptr) != napi_ok || argc != 4 ||
      napi_unwrap(env, args[0], reinterpret_cast<void**>(&surface)) != napi_ok || !surface ||
      napi_get_value_double(env, args[1], &width) != napi_ok ||
      napi_get_value_double(env, args[2], &height) != napi_ok ||
      napi_get_value_bool(env, args[3], &shown) != napi_ok) {
    napi_throw_type_error(env, nullptr, "Pass the workspace, viewport size, and visibility.");
    return nullptr;
  }
  if (shown != surface->shown) {
    mooncast_workspace_visible(surface->host.session_id(), shown ? 1 : 0);
    surface->shown = shown;
  }
  auto area = surface->host.hosted_bounds(width, height);
  napi_value result;
  napi_create_array_with_length(env, area ? 4 : 0, &result);
  if (area) {
    const double values[] = {area->x, area->y, area->width, area->height};
    for (uint32_t index = 0; index < 4; ++index) {
      napi_value value;
      napi_create_double(env, values[index], &value);
      napi_set_element(env, result, index, value);
    }
  }
  return result;
}

napi_value initialize(napi_env env, napi_value exports) {
  napi_property_descriptor methods[] = {
      {"create", nullptr, create, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"bounds", nullptr, bounds, nullptr, nullptr, nullptr, napi_default, nullptr},
  };
  napi_define_properties(env, exports, sizeof(methods) / sizeof(methods[0]), methods);
  return exports;
}

napi_module workspace_module = {
    .nm_version = 1, .nm_register_func = initialize, .nm_modname = "mooncast_workspace",
};
}  // namespace

extern "C" __attribute__((constructor)) void RegisterMooncastWorkspace() {
  napi_module_register(&workspace_module);
}
