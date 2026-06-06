// sherpa-onnx/csrc/webgpu-test.cc
//
// Copyright (c)  2026  Xiaomi Corporation

#include <string>

#include "gtest/gtest.h"
#include "onnxruntime_cxx_api.h"  // NOLINT
#include "sherpa-onnx/csrc/session.h"

namespace sherpa_onnx {

TEST(WebGPU, RegisterExecutionProviderLibrary) {
#if ORT_API_VERSION >= 24
  Ort::Env env(ORT_LOGGING_LEVEL_ERROR, "sherpa-onnx-webgpu-test");
  auto session_options = GetSessionOptions(1, "webgpu");
  (void)session_options;

  bool found = false;
  for (const auto &device : env.GetEpDevices()) {
    if (std::string(device.EpName()) == "WebGpuExecutionProvider") {
      found = true;
      break;
    }
  }
  EXPECT_TRUE(found);
#else
  FAIL() << "WebGPU requires onnxruntime >= 1.24.4";
#endif
}

}  // namespace sherpa_onnx
