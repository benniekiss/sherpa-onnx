// sherpa-onnx/csrc/provider-test.cc
//
// Copyright (c)  2026  Xiaomi Corporation

#include "sherpa-onnx/csrc/provider.h"

#include "gtest/gtest.h"

namespace sherpa_onnx {

TEST(Provider, StringToProvider) {
  EXPECT_EQ(StringToProvider("cpu"), Provider::kCPU);
  EXPECT_EQ(StringToProvider("CUDA"), Provider::kCUDA);
  EXPECT_EQ(StringToProvider("WebGPU"), Provider::kWebGPU);
}

}  // namespace sherpa_onnx
