// sherpa-onnx/csrc/webgpu-test.cc
//
// Copyright (c)  2026  Xiaomi Corporation

#include <string>

#include "gtest/gtest.h"
#include "onnxruntime_cxx_api.h"  // NOLINT
#include "sherpa-onnx/csrc/session.h"

namespace sherpa_onnx {
namespace {

size_t CountWebGpuDevices(const Ort::Env &env) {
  size_t count = 0;
  for (const auto &device : env.GetEpDevices()) {
    if (std::string(device.EpName()) == "WebGpuExecutionProvider") {
      ++count;
    }
  }
  return count;
}

}  // namespace

TEST(WebGPU, RegisterExecutionProviderLibrary) {
#if ORT_API_VERSION >= 24
  Ort::Env env(ORT_LOGGING_LEVEL_ERROR, "sherpa-onnx-webgpu-test");
  auto session_options = GetSessionOptions(1, "webgpu");
  const size_t device_count = CountWebGpuDevices(env);
  ASSERT_GT(device_count, 0);

  // Registration is process-wide and idempotent.
  auto second_session_options = GetSessionOptions(1, "WEBGPU");
  EXPECT_EQ(CountWebGpuDevices(env), device_count);

  (void)session_options;
  (void)second_session_options;
#else
  FAIL() << "WebGPU requires onnxruntime >= 1.24.4";
#endif
}

}  // namespace sherpa_onnx
