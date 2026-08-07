# Copyright (c)  2026  Xiaomi Corporation

if(NOT BUILD_SHARED_LIBS)
  message(FATAL_ERROR "WebGPU requires shared libraries. BUILD_SHARED_LIBS: ${BUILD_SHARED_LIBS}")
endif()

if(NOT SHERPA_ONNX_ENABLE_WEBGPU)
  message(FATAL_ERROR "This file is for WebGPU. Given SHERPA_ONNX_ENABLE_WEBGPU: ${SHERPA_ONNX_ENABLE_WEBGPU}")
endif()

if(CMAKE_SYSTEM_NAME STREQUAL Darwin)
  if(x86_64 IN_LIST CMAKE_OSX_ARCHITECTURES OR
      (NOT CMAKE_OSX_ARCHITECTURES AND NOT CMAKE_SYSTEM_PROCESSOR STREQUAL arm64))
    message(FATAL_ERROR "The WebGPU plugin package supports macOS arm64 only")
  endif()

  set(onnxruntime_webgpu_RUNTIME_ID "osx-arm64")
  set(onnxruntime_webgpu_FILENAMES
    libonnxruntime_providers_webgpu.dylib
  )
elseif(CMAKE_SYSTEM_NAME STREQUAL Linux)
  if(NOT CMAKE_SYSTEM_PROCESSOR MATCHES "^(x86_64|amd64|AMD64)$")
    message(FATAL_ERROR "The WebGPU plugin package supports Linux x64 only")
  endif()

  set(onnxruntime_webgpu_RUNTIME_ID "linux-x64")
  set(onnxruntime_webgpu_FILENAMES
    libonnxruntime_providers_webgpu.so
  )
elseif(WIN32)
  if(CMAKE_VS_PLATFORM_NAME MATCHES "^(ARM64|arm64)$" OR
      CMAKE_SYSTEM_PROCESSOR MATCHES "^(ARM64|arm64|aarch64)$")
    set(onnxruntime_webgpu_RUNTIME_ID "win-arm64")
  elseif(CMAKE_VS_PLATFORM_NAME MATCHES "^(x64|X64)$" OR
      CMAKE_SYSTEM_PROCESSOR MATCHES "^(AMD64|amd64|x86_64)$")
    set(onnxruntime_webgpu_RUNTIME_ID "win-x64")
  else()
    message(FATAL_ERROR "The WebGPU plugin package supports Windows x64 and arm64 only")
  endif()

  set(onnxruntime_webgpu_FILENAMES
    onnxruntime_providers_webgpu.dll
    dxcompiler.dll
    dxil.dll
  )
else()
  message(FATAL_ERROR "The WebGPU plugin package supports Linux, macOS, and Windows only")
endif()

include(FetchContent)

set(onnxruntime_webgpu_VERSION "0.1.0")
set(onnxruntime_webgpu_URL "https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime.ep.webgpu/0.1.0/microsoft.ml.onnxruntime.ep.webgpu.0.1.0.nupkg")
set(onnxruntime_webgpu_HASH "SHA256=1903686e76064e0f91a0439b4c629386c287ad3bc5d17635fad1f69eb9b18197")
set(onnxruntime_webgpu_FILENAME
  "microsoft.ml.onnxruntime.ep.webgpu.${onnxruntime_webgpu_VERSION}.nupkg"
)
set(onnxruntime_webgpu_LEGACY_FILENAME
  "Microsoft.ML.OnnxRuntime.EP.WebGpu.${onnxruntime_webgpu_VERSION}.nupkg"
)

# If you don't have access to the Internet, download the package to one of
# these locations.
set(possible_file_locations
  $ENV{HOME}/Downloads/${onnxruntime_webgpu_FILENAME}
  $ENV{HOME}/Downloads/${onnxruntime_webgpu_LEGACY_FILENAME}
  ${CMAKE_SOURCE_DIR}/${onnxruntime_webgpu_FILENAME}
  ${CMAKE_SOURCE_DIR}/${onnxruntime_webgpu_LEGACY_FILENAME}
  ${CMAKE_BINARY_DIR}/${onnxruntime_webgpu_FILENAME}
  ${CMAKE_BINARY_DIR}/${onnxruntime_webgpu_LEGACY_FILENAME}
)

if(WIN32)
  list(APPEND possible_file_locations
    $ENV{TMP}/${onnxruntime_webgpu_FILENAME}
    $ENV{TMP}/${onnxruntime_webgpu_LEGACY_FILENAME}
    $ENV{TEMP}/${onnxruntime_webgpu_FILENAME}
    $ENV{TEMP}/${onnxruntime_webgpu_LEGACY_FILENAME}
  )
else()
  list(APPEND possible_file_locations
    /tmp/${onnxruntime_webgpu_FILENAME}
    /tmp/${onnxruntime_webgpu_LEGACY_FILENAME}
  )
endif()

foreach(f IN LISTS possible_file_locations)
  if(EXISTS "${f}")
    set(onnxruntime_webgpu_URL "${f}")
    file(TO_CMAKE_PATH "${onnxruntime_webgpu_URL}" onnxruntime_webgpu_URL)
    message(STATUS "Found local downloaded onnxruntime WebGPU plugin: ${onnxruntime_webgpu_URL}")
    break()
  endif()
endforeach()

FetchContent_Declare(onnxruntime_webgpu
  URL ${onnxruntime_webgpu_URL}
  URL_HASH ${onnxruntime_webgpu_HASH}
)

FetchContent_GetProperties(onnxruntime_webgpu)
if(NOT onnxruntime_webgpu_POPULATED)
  message(STATUS "Downloading onnxruntime WebGPU plugin from ${onnxruntime_webgpu_URL}")
  FetchContent_Populate(onnxruntime_webgpu)
endif()
message(STATUS "onnxruntime WebGPU plugin is downloaded to ${onnxruntime_webgpu_SOURCE_DIR}")

set(onnxruntime_webgpu_NATIVE_DIR
  "${onnxruntime_webgpu_SOURCE_DIR}/runtimes/${onnxruntime_webgpu_RUNTIME_ID}/native"
)
set(onnxruntime_webgpu_lib_files)
foreach(filename IN LISTS onnxruntime_webgpu_FILENAMES)
  set(path "${onnxruntime_webgpu_NATIVE_DIR}/${filename}")
  if(NOT EXISTS "${path}")
    message(FATAL_ERROR "${path} does not exist")
  endif()
  list(APPEND onnxruntime_webgpu_lib_files "${path}")
  if(filename MATCHES "onnxruntime_providers_webgpu")
    set(onnxruntime_webgpu_PROVIDER_LIB "${path}")
    set(onnxruntime_webgpu_PROVIDER_FILENAME "${filename}")
  endif()
endforeach()

message(STATUS
  "Use onnxruntime WebGPU plugin for ${onnxruntime_webgpu_RUNTIME_ID}: ${onnxruntime_webgpu_lib_files}"
)

if(WIN32)
  set(onnxruntime_webgpu_OUTPUT_DIR "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}")
  if(CMAKE_CONFIGURATION_TYPES)
    string(APPEND onnxruntime_webgpu_OUTPUT_DIR "/${CMAKE_BUILD_TYPE}")
  endif()
else()
  set(onnxruntime_webgpu_OUTPUT_DIR "${CMAKE_LIBRARY_OUTPUT_DIRECTORY}")
endif()

file(COPY ${onnxruntime_webgpu_lib_files}
  DESTINATION "${onnxruntime_webgpu_OUTPUT_DIR}"
)
set(onnxruntime_webgpu_OUTPUT_PROVIDER_LIB
  "${onnxruntime_webgpu_OUTPUT_DIR}/${onnxruntime_webgpu_PROVIDER_FILENAME}"
)

if(WIN32)
  install(FILES ${onnxruntime_webgpu_lib_files} DESTINATION bin)
  # Keep the existing Windows package layout, which includes runtime DLLs in
  # both bin and lib.
  install(FILES ${onnxruntime_webgpu_lib_files} DESTINATION lib)
else()
  install(FILES ${onnxruntime_webgpu_lib_files} DESTINATION lib)
endif()
