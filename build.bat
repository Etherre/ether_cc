@echo off
REM 指定 CMake 4.2 的路径（根据你的实际安装位置修改）
set CMAKE_PATH=E:\Code\Tools\Cpp\CMake\bin\cmake.exe
set MINGW_PATH=E:\Code\mingw64

REM 检查 CMake 是否存在
if not exist "%CMAKE_PATH%" (
    echo 错误: 找不到 CMake，请检查路径
    pause
    exit /b 1
)

REM 检查 MinGW 是否存在
if not exist "%MINGW_PATH%\bin\gcc.exe" (
    echo 错误: 找不到 MinGW GCC 编译器
    echo 请检查路径: %MINGW_PATH%
    echo.
    echo 如果没有安装 MinGW，请从以下地址下载:
    echo https://winlibs.com/
    echo 或 https://www.mingw-w64.org/
    pause
    exit /b 1
)

REM 删除旧的构建目录（清除缓存）
if exist build (
    echo 清理旧的构建缓存...
    rmdir /s /q build
)

REM 创建新的构建目录
mkdir build
cd build

REM 使用 MinGW Makefiles 生成器配置项目
echo configuring project...
"%CMAKE_PATH%" -G "MinGW Makefiles" -DCMAKE_C_COMPILER=%MINGW_PATH%\bin\gcc.exe ..

if %errorlevel% neq 0 (
    echo.
    echo 错误: CMake 配置失败
    pause
    exit /b 1
)

REM 构建
echo.
echo building...
"%CMAKE_PATH%" --build .

if %errorlevel% neq 0 (
    echo.
    echo 错误: 构建失败
    pause
    exit /b 1
)

echo.
echo ================================
echo build complete!
echo ================================
