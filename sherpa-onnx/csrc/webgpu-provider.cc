// sherpa-onnx/csrc/webgpu-provider.cc
//
// Copyright (c)  2026  Xiaomi Corporation

#include "sherpa-onnx/csrc/webgpu-provider.h"

#include <cstdlib>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

#include "onnxruntime_cxx_api.h"  // NOLINT
#include "sherpa-onnx/csrc/macros.h"
#if defined(_WIN32)
#include "sherpa-onnx/csrc/text-utils.h"
#endif

namespace sherpa_onnx {
namespace {

#if defined(SHERPA_ONNX_ENABLE_WEBGPU) && SHERPA_ONNX_ENABLE_WEBGPU == 1 && \
    ORT_API_VERSION >= 24

using Candidate = std::pair<std::basic_string<ORTCHAR_T>, std::string>;

std::vector<Candidate> GetWebGpuLibraryCandidates() {
  std::vector<Candidate> candidates;

  const char *env_path = std::getenv("SHERPA_ONNX_WEBGPU_LIBRARY_PATH");
  if (env_path && env_path[0] != '\0') {
#if defined(_WIN32)
    candidates.emplace_back(ToWideString(env_path), env_path);
#else
    candidates.emplace_back(env_path, env_path);
#endif
  }

#if defined(_WIN32)
  candidates.emplace_back(ORT_TSTR("onnxruntime_providers_webgpu.dll"),
                          "onnxruntime_providers_webgpu.dll");
#elif defined(__APPLE__)
  candidates.emplace_back(
      ORT_TSTR("@loader_path/libonnxruntime_providers_webgpu.dylib"),
      "@loader_path/libonnxruntime_providers_webgpu.dylib");
  candidates.emplace_back(
      ORT_TSTR("@executable_path/../lib/"
               "libonnxruntime_providers_webgpu.dylib"),
      "@executable_path/../lib/libonnxruntime_providers_webgpu.dylib");
  candidates.emplace_back(ORT_TSTR("libonnxruntime_providers_webgpu.dylib"),
                          "libonnxruntime_providers_webgpu.dylib");
#else
  candidates.emplace_back(
      ORT_TSTR("$ORIGIN/libonnxruntime_providers_webgpu.so"),
      "$ORIGIN/libonnxruntime_providers_webgpu.so");
  candidates.emplace_back(ORT_TSTR("libonnxruntime_providers_webgpu.so"),
                          "libonnxruntime_providers_webgpu.so");
#endif

  return candidates;
}

bool HasWebGpuDevice(const Ort::Env &env) {
  for (const auto &device : env.GetEpDevices()) {
    if (std::string(device.EpName()) == "WebGpuExecutionProvider") {
      return true;
    }
  }
  return false;
}

class WebGpuProviderRegistration {
 public:
  WebGpuProviderRegistration()
      : env_(ORT_LOGGING_LEVEL_ERROR, "sherpa-onnx-webgpu") {
    if (HasWebGpuDevice(env_)) {
      registered_ = true;
      return;
    }

    std::ostringstream errors;
    for (const auto &candidate : GetWebGpuLibraryCandidates()) {
      try {
        env_.RegisterExecutionProviderLibrary("webgpu_ep", candidate.first);
        registered_ = HasWebGpuDevice(env_);
        if (registered_) {
          return;
        }
        errors << candidate.second
               << ": registered successfully but reported no WebGPU device";
        break;
      } catch (const Ort::Exception &e) {
        if (errors.tellp() > 0) {
          errors << "; ";
        }
        errors << candidate.second << ": " << e.what();
      }
    }

    SHERPA_ONNX_LOGE(
        "Failed to register WebGPU execution provider library. Attempts: "
        "%s. Set SHERPA_ONNX_WEBGPU_LIBRARY_PATH to the full path of the "
        "WebGPU provider library if needed.",
        errors.str().c_str());
  }

  bool IsRegistered() const { return registered_; }

 private:
  Ort::Env env_;
  bool registered_ = false;
};

#endif

}  // namespace

bool RegisterWebGpuExecutionProvider() {
#if defined(SHERPA_ONNX_ENABLE_WEBGPU) && SHERPA_ONNX_ENABLE_WEBGPU == 1 && \
    ORT_API_VERSION >= 24
  static const WebGpuProviderRegistration registration;
  return registration.IsRegistered();
#else
  return false;
#endif
}

}  // namespace sherpa_onnx
