// sherpa-onnx/csrc/webgpu-provider.h
//
// Copyright (c)  2026  Xiaomi Corporation

#ifndef SHERPA_ONNX_CSRC_WEBGPU_PROVIDER_H_
#define SHERPA_ONNX_CSRC_WEBGPU_PROVIDER_H_

namespace sherpa_onnx {

// Loads and registers the WebGPU execution provider once for the process.
// Returns true when WebGPU is available for subsequently created sessions.
bool RegisterWebGpuExecutionProvider();

}  // namespace sherpa_onnx

#endif  // SHERPA_ONNX_CSRC_WEBGPU_PROVIDER_H_
