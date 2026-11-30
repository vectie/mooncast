#ifndef MOONCAST_NATIVE_STUDIO_SURFACE_H
#define MOONCAST_NATIVE_STUDIO_SURFACE_H

#include "raster_host.h"

#include <moonbit.h>

#include <cstring>
#include <string>
#include <string_view>

extern "C" {
void mooncast_native_close(uint64_t session);
moonbit_bytes_t mooncast_native_next(uint64_t session);
void mooncast_native_post(uint64_t session, moonbit_bytes_t data);
}

namespace mooncast {

class StudioSurface {
 public:
  StudioSurface(const void* font, size_t length, loppia::RasterHost::RequestFrame update, void* context)
      : raster(font, length, update, context) {}

  ~StudioSurface() {
    if (raster.ready()) mooncast_native_close(raster.session_id());
  }

  void send(std::string_view json) {
    if (!raster.ready() || json.empty() || json.size() > 32 * 1024 * 1024) return;
    auto data = moonbit_make_bytes_raw(static_cast<int32_t>(json.size()));
    std::memcpy(data, json.data(), json.size());
    mooncast_native_post(raster.session_id(), data);
  }

  std::string next() {
    auto data = mooncast_native_next(raster.session_id());
    std::string value(reinterpret_cast<const char*>(data), Moonbit_array_length(data));
    moonbit_decref(data);
    return value;
  }

  loppia::RasterHost raster;
};

}  // namespace mooncast
#endif
