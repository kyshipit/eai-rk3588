cmake_minimum_required(VERSION 3.10)
message(STATUS "cmake version ${CMAKE_VERSION}")

# ===== 板端原生编译分支：cmake -DBUILD_MODE=board =====
if(BUILD_MODE STREQUAL "board")
    include(${CMAKE_CURRENT_LIST_DIR}/CMakeLists.txt.board)
    return()
endif()
# =======================================================

project(eai_rk3588_app)
set(TOOLCHAIN_DIR /opt/atk-dlrk3588-toolchain)
set(CMAKE_CXX_COMPILER ${TOOLCHAIN_DIR}/bin/aarch64-buildroot-linux-gnu-g++)
set(CMAKE_C_COMPILER ${TOOLCHAIN_DIR}/bin/aarch64-buildroot-linux-gnu-gcc)
set(SYSROOT ${TOOLCHAIN_DIR}/aarch64-buildroot-linux-gnu/sysroot/usr/include)
set(CMAKE_SYSROOT ${TOOLCHAIN_DIR}/aarch64-buildroot-linux-gnu/sysroot)
set(CMAKE_CXX_STANDARD 11)
add_definitions(-g -O0 -ggdb -gdwarf -funwind-tables -rdynamic)
add_definitions(-Wno-write-strings -Wno-return-type)

set(rknpu_yolov5_file rknpu2/yolov5.cc)
add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/ 3rdparty.out)
add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/utils/ utils.out)

include_directories(${SYSROOT})
include_directories(${SYSROOT}/opencv4)
set(OPENCV_LIBS opencv_core opencv_flann opencv_videoio opencv_video opencv_highgui opencv_imgcodecs opencv_imgproc opencv_dnn)

set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

set(RKLLM_API_DIR ${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/rkllm)
set(LIBRKLLMRT ${RKLLM_API_DIR}/lib/librkllmrt.so)
set(LIBGOMP ${RKLLM_API_DIR}/lib/libgomp/libgomp.so)

set(RUNTIME_SRC
    app/main.cc
    app/console_ui/console_ui.cpp
    app/reference_vision_loop.cpp
    engine/pipeline.cpp
    engine/thread_pool.cpp
    platform/model_coordinator.cpp
    platform/llm_greeting.cpp
    capture/camera_source.cpp
    capture/frame_transform.cpp
    display/opencv_display_sink.cpp
    display/result_overlay.cpp
    adapters/yolo/yolo_adapter.cpp
    adapters/yolo/yolo_postprocess.cpp
    adapters/scrfd/scrfd_adapter.cpp
    adapters/scrfd/scrfd_postprocess.cpp
    adapters/llm/rkllm_session.cpp
    adapters/llm/llm_worker.cpp
    adapters/melotts/melotts_engine.cc
    adapters/melotts/melotts_process.cc
    adapters/melotts/melotts_session.cpp
    voice/tts_worker.cpp
    voice/audio_player.cpp
    voice/tts_text_sanitizer.cpp
    voice/tts_ingress.cpp
    voice/tts_planner.cpp
    voice/voice_reply_bridge.cpp
)

add_executable(edgeai_app ${RUNTIME_SRC})

# 预编译 libsndfile.a 未带 -fPIC，PIE 链接会失败；可执行文件关闭 PIE。
target_link_options(edgeai_app PRIVATE -no-pie)

target_link_libraries(edgeai_app
    imageutils
    fileutils
    imagedrawing
    audioutils
    ${OPENCV_LIBS}
    ${LIBRKNNRT}
    ${LIBRKLLMRT}
    ${LIBGOMP}
)

set(THREADS_PREFER_PTHREAD_FLAG ON)
find_package(Threads REQUIRED)
target_link_libraries(edgeai_app Threads::Threads)

target_include_directories(edgeai_app PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/adapters/yolo
    ${CMAKE_CURRENT_SOURCE_DIR}/adapters/scrfd
    ${CMAKE_CURRENT_SOURCE_DIR}/adapters/llm
    ${CMAKE_CURRENT_SOURCE_DIR}/adapters/melotts
    ${CMAKE_CURRENT_SOURCE_DIR}/voice
    ${CMAKE_CURRENT_SOURCE_DIR}/utils
    ${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/timer
    ${RKLLM_API_DIR}/include
    ${LIBRKNNRT_INCLUDES}
)

install(TARGETS edgeai_app DESTINATION .)
install(FILES ${LIBRKNNRT} DESTINATION lib)
install(FILES ${LIBRKLLMRT} ${LIBGOMP} DESTINATION lib)
install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/../model/coco_80_labels_list.txt DESTINATION ./model)
install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/../model/yolov5.rknn DESTINATION model OPTIONAL)
install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/../model/scrfd.rknn DESTINATION model OPTIONAL)
install(FILES
    ${CMAKE_CURRENT_SOURCE_DIR}/../model/encoder-ZH_MIX_EN.rknn
    ${CMAKE_CURRENT_SOURCE_DIR}/../model/decoder-ZH_MIX_EN.rknn
    ${CMAKE_CURRENT_SOURCE_DIR}/../model/lexicon.txt
    ${CMAKE_CURRENT_SOURCE_DIR}/../model/tokens.txt
    DESTINATION model OPTIONAL)
file(GLOB CONFIG_FILES "${CMAKE_CURRENT_SOURCE_DIR}/config/*.yaml")
install(FILES ${CONFIG_FILES} DESTINATION config)
