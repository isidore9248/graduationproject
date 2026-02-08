# ORB-SLAM3 安装与使用说明

## 1. 下载依赖与源代码

```bash

sudo apt install git cmake gcc g++ mlocate
git clone https://github.com/stevenlovegrove/Pangolin.git
git clone https://github.com/zang09/ORB-SLAM3-STEREO-FIXED.git
git clone -b humble https://github.com/ros-perception/vision_opencv
git clone  https://github.com/zang09/ORB_SLAM3_ROS2.git

```

## 2. 安装 Pangolin

```bash
# which python3 # 通常输出 /usr/bin/python3
# cd /home/ros2/orb_slam3/Pangolin
cd build
cmake .. #-DPython3_EXECUTABLE=/usr/bin/python3
make -j$(nproc)
sudo make install
sudo ldconfig
./examples/HelloPangolin/HelloPangolin 
# 出现方块即安装成功
```

### 2.1 遇到以下报错
```CMake Error at cmake/MakePythonWheel.cmake:43 (message):
  Python module `wheel.bdist_wheel` required for correct wheel filename
  generation.
Call Stack (most recent call first):
  components/pango_python/CMakeLists.txt:99 (MakeWheel)
  CMakeLists.txt:125 (include)
```

```bash
sudo apt update
sudo apt install python3-wheel
```


## 3. 安装 OpenCV 4.2

```bash
sudo apt-get update
sudo apt-get install libgtk2.0-dev pkg-config
cd ~/opencv4.2
wget -O opencv.zip https://github.com/opencv/opencv/archive/4.2.0.zip
unzip opencv.zip
mkdir build
cd build
# cmake配置，注意需要打开WITH_GTK，否则后续GUI显示可能会出现问题
cmake -D CMAKE_BUILD_TYPE=Release \
      -D CMAKE_INSTALL_PREFIX=/usr/local \
      -D WITH_GTK=ON ..
make -j$(nproc)
sudo make install 
```

### 3.1 如遇下载 ippicv 失败

编辑 `opencv-4.2.0/3rdparty/ippicv/ippicv.cmake`，将第 47 行：

```
"https://raw.githubusercontent.com/opencv/opencv_3rdparty/${IPPICV_COMMIT}ippicv/"
```

改为：

```
"file:/home/ros2/opencv4.2/"
```

### 3.2 编译 OpenCV 报错

报错信息：
```
error: ‘sleep_for’ is not a member of ‘std::this_thread’
448 | std::this_thread::sleep_for(std::chrono::milliseconds{2});
```

解决方法：  
根据提示在 `opencv-4.2.0/modules/gapi/test/gapi_async_test.cpp` 以及 `test_precomp.hpp` 中添加：

```cpp
#include <thread>
```

## 4. 安装 vision_opencv（cv_bridge）

```bash
git clone -b humble https://github.com/ros-perception/vision_opencv
cd vision_opencv/cv_bridge/
mkdir build
cd build/
cmake -DCMAKE_INSTALL_PREFIX=/opt/ros/humble ..
make -j$(nproc)
sudo make install
```


### 5.1 可视化设置

编辑 `Examples/Monocular/mono_euroc.cc` 第 83 行，打开可视化：

```cpp
ORB_SLAM3::System SLAM(argv[1], argv[2], ORB_SLAM3::System::MONOCULAR, true);
```

### 5.2 编译 ORB-SLAM3

```bash
cd ~/orb_slam3/ORB-SLAM3-STEREO-FIXED
./build.sh
```

## 6. 数据集下载

EuRoC 数据集下载地址：

```
https://www.research-collection.ethz.ch/entities/researchdata/bcaf173e-5dac-484b-bc37-faf97a594f1f
```

## 7. 运行 ORB-SLAM3


```bash
cd ORB_SLAM3
cd Examples
./Monocular/mono_euroc ../Vocabulary/ORBvoc.txt ./Monocular/EuRoC.yaml /home/ros2/graduation-project/dataset/MH01 ./Monocular/EuRoC_TimeStamps/MH01.txt
```

## 8. 编译ORB-SLAM3-ROS2

### 8.1 安装ros2依赖
```bash
sudo apt install ros-$ROS_DISTRO-vision-opencv && sudo apt install ros-$ROS_DISTRO-message-filters
```

```bash
mkdir -p ros2slam3_ws/src
cd ros2slam3_ws/src
git clone https://github.com/zang09/ORB_SLAM3_ROS2.git
```


### 8.2 在cmakeList.txt中 添加
```cmakelist
find_package(OpenCV REQUIRED)

include_directories(
  /home/ros2/graduation-project/ORB-SLAM3-STEREO-FIXED/Thirdparty/Sophus
  /home/ros2/graduation-project/ORB-SLAM3-STEREO-FIXED/Thirdparty/Sophus/sophus
)

# [OpenCV库路径显式添加]
set(OpenCV_LIB_DIR /home/ros2/opencv4.2/opencv-4.2.0/build/lib)
link_directories(${OpenCV_LIB_DIR})

```

并且在每一个ament_target_dependencies后添加
```cmakelist
target_link_libraries(xxx ${OpenCV_LIBS} opencv_calib3d)
```
eg.
```cmakelist
ament_target_dependencies(rgbd rclcpp sensor_msgs cv_bridge message_filters ORB_SLAM3 Pangolin)
target_link_libraries(rgbd ${OpenCV_LIBS} opencv_calib3d)

```

修改 CMakeLists.txt，将第 5 行代码里的路径修改为你自己本机 ROS2 site-packages 的路径
```cmakelist
set(ENV{PYTHONPATH} "/opt/ros/humble/lib/python3.10/site-packages/")
```

修改 CMakeModules/FindORB_SLAM3.cmake，将第 8 行代码里的路径修改为你自己本机安装的 ORB_SLAM3 的路径
```cmakelist
set(ORB_SLAM3_ROOT_DIR "/home/ros2/graduation-project/ORB-SLAM3-STEREO-FIXED")
```

### 8.3 编译&运行
```bash
colcon build --symlink-install --packages-select orbslam3
source ./install/setup.bash
ros2 run orbslam3 mono src/config/ORBvoc.txt src/config/TUM1.yaml
```

