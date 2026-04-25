cmake_minimum_required(VERSION 4.2)
project(ether_cc C)

set(CMAKE_C_STANDARD 11)

# 第一阶段的编译器（C语言实现）
add_executable(ethcc_v0 stage1/ethcc_v0.c)

# 运行时库
add_library(eth_runtime runtime/runtime.c)

# 设置输出目录
set_target_properties(ethcc_v0 PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})
