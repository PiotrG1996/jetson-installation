# Nvidia Jetson with ROS for Computer Vision

[![Build Jetson Images](https://github.com/PiotrG1996/jetson-installation/actions/workflows/jetson-standard-images.yml/badge.svg)](https://github.com/PiotrG1996/jetson-installation/actions/workflows/jetson-standard-images.yml)
[![Build and Deploy Jetson Image](https://github.com/PiotrG1996/jetson-installation/actions/workflows/jetson-ansible-image.yml/badge.svg)](https://github.com/PiotrG1996/jetson-installation/actions/workflows/jetson-ansible-image.yml)
[![ROS Humble YOLO Jetson Nano](https://github.com/PiotrG1996/jetson-installation/actions/workflows/jetson-ROS-YOLO.yml/badge.svg)](https://github.com/PiotrG1996/jetson-installation/actions/workflows/jetson-ROS-YOLO.yml)

## Table of Contents

1. [🚀 Nvidia Jetson Boards - Motivation](#nvidia-jetson-boards---motivation)
2. [🛠️ Supported JETSON Boards](#supported-jetson-boards)
3. [📋 Specification](#specification)
4. [🔨 Build the Jetson Image Yourself](#build-the-jetson-image-yourself)
5. [💾 Flashing the Image into Your Board](#flashing-the-image-into-your-board)
6. [📚 Nvidia Libraries](#nvidia-libraries)
7. [🐳 Jetson Nano Docker](#jetson-nano-docker)
   - [🔧 Docker buildx for ARM64 Platform (for AMD64 Systems)](#docker-buildx-for-arm64-platform-for-amd64-systems)
   - [📜 Docker Container List](#docker-container-list)
     - [🌟 Jetson Ubuntu Foxy Base Image](#jetson-ubuntu-foxy-base-image)
     - [🧩 Jetson Ubuntu Foxy Minimal Image](#jetson-ubuntu-foxy-minimal-image)
     - [🔬 Jetson ROS Humble Core Image](#jetson-ros-humble-core-image)
     - [🔲 Jetson ROS Humble Base Image](#jetson-ros-humble-base-image)
     - [📈 Jetson Ubuntu Foxy Pytorch 1.13 Image](#jetson-ubuntu-foxy-pytorch-113-image)
     - [⚙️ Jetson Ubuntu Foxy Pytorch 1.13 with TensorRT Image](#jetson-ubuntu-foxy-pytorch-113-with-tensorrt-image)
     - [🔧 Jetson Ubuntu Foxy Humble Core Pytorch 1.13 Image](#jetson-ubuntu-foxy-humble-core-pytorch-113-image)
8. [🤖 Jetson Nano with ROS2](#jetson-nano-with-ros2)
   - [🔧 Setup](#setup)
   - [⚖️ System Setup Comparison](#system-setup-comparison)
9. [🧠 Jetson ROS2 with YOLO](#jetson-ros2-with-yolo)
   - [📜 Docker Usage by Adding to compose.yml File](#docker-usage-by-adding-to-composeyml-file)
     - [🔍 Supported Platforms](#supported-platforms)
   - [🔧 Docker Usage with This Repository](#docker-usage-with-this-repository)
     - [💻 On AMD64](#on-amd64)
     - [🧩 On Jetson Nano](#on-jetson-nano)
   - [⚙️ Native Usage](#native-usage)
   - [🔍 Parameter Description](#parameter-description)
10. [📖 How to Use Jetson Copilot](#Jetson-Copilot-Offline-Setup-Guide)
    - [🔍 Interact with the Plain Llama3 (8 Billion Parameters)](#interact-with-the-plain-llama3-8-billion-parameters)
    - [❓ Ask Jetson-Related Questions Using Pre-Built Index](#ask-jetson-related-questions-using-pre-built-index)
    - [🛠️ Build Your Own Index Based on Your Documents](#build-your-own-index-based-on-your-documents)
    - [🔬 Test Different LLM or Embedding Models](#test-different-llm-or-embedding-models)


## Nvidia Jetson Boards - motivation

The development of minimalist images for Nvidia Jetson boards addresses the challenge posed by the large size and excessive pre-installed packages of official Jetson images. These packages often consume significant disk space and memory, which can be detrimental to performance in resource-constrained environments. These minimalist images aim to provide a streamlined alternative, optimizing both space and resource utilization.

## Supported JETSON boards [official source](https://developer.nvidia.com/embedded/downloads/#?tx=$product,jetson_nano)

✅ Jetson Nano / Jetson Nano 2GB

✅ Jetson Orin Nano

✅ Jetson AGX Xavier

✅ Jetson Xavier NX

## Specification

**Supported Ubuntu releases**: 20.04, 22.04, 24.04

**L4T versions**: 32.x, 35.x, 36.x

> [!IMPORTANT]
> For jetson orin nano, you might need to update the firmware before being able to use an image based on l4t 36.x
>
> check this [link](https://www.jetson-ai-lab.com/initial_setup_jon.html) for more information.



## Build the jetson image yourself

> [!NOTE]
> Building the jetson image has been tested on Linux machines.

Building the jetson image is fairly easy. All you need to have is the following tools installed on your machine.

- [podman](https://github.com/containers/podman)
- [just](https://github.com/casey/just)
- [jq](https://github.com/stedolan/jq)
- [qemu-user-static]()

Start by cloning the repository from github

```bash
git clone https://github.com/PiotrG1996/jetson-installation
cd jetson-image/jetson-standard-images
```



Then create a new rootfs with the desired ubuntu version.

> [!NOTE]
> Only the orin family boards can use ubuntu 24.04

For ubuntu 22.04

```
just build-jetson-rootfs 20.04
```

This will create the rootfs in the `rootfs` directory.

> [!TIP]
> You can modify the `Containerfile.rootfs.*` files to add any tool or configuration that you will need in the final image.

Next, use the following command to build the Jetson image:

```
$ just build-jetson-image -b <board> -r <revision> -d <device> -l <l4t version>
```

> [!TIP]
> If you wish to add some specific nvidia packages that are present in the `common` section from [this link](https://repo.download.nvidia.com/jetson/)
> such as `libcudnn8` for instance, then edit the file`l4t_packages.txt` in the root directory, add list each package name on separate line.

For example, to build an image for `jetson-orin-nano` board:

```bash
$ just build-jetson-image -b jetson-orin-nano -d SD -l 36
```

Run with `-h` for more information

```bash
just build-jetson-image -h
```

> [!NOTE]
> Not every jetson board can be updated to the latest l4t version.
>
> Check this [link](https://developer.nvidia.com/embedded/jetson-linux-archive) for more information.

The Jetson image will be built and saved in the current directory in a file named `jetson.img`

## Flashing the image into your board

To flash the jetson image, just run the following command:

```
$ sudo just flash-jetson-image <jetson image file> <device>
```

Where `device` is the name of the sdcard/usb identified by your system.
For instance, if your sdard is recognized as `/dev/sda`, then replace `device` by `/dev/sda`

> [!NOTE]
> There are numerous tools out there to flash images to sd card that you can use. I stick with `dd` as it's simple and does the job.

## Nvidia Libraries

Once you boot the board with the new image, then you can install Nvidia libraries using `apt`

```bash
$ sudo apt install -y libcudnn8 libcudnn8-dev ...
```


# Jetson Nano Docker

> [!NOTE]
> This is an modified [nvcr.io/nvidia/l4t-base:r32.7.1](https://catalog.ngc.nvidia.com/orgs/nvidia/containers/l4t-base/tags) container. The container has been modified by upgrading core **Ubuntu 18.04** to **Ubuntu 20.04**. 


> [!TIP]
> [dusty-nv/jetson-containers](https://github.com/dusty-nv/jetson-containers) allows building containers for Jetson nano but they are based on offical [nvcr.io/nvidia/l4t-base:r32.7.1](https://catalog.ngc.nvidia.com/orgs/nvidia/containers/l4t-base/tags) which is based on Ubuntu 18.04 and is limited by Python 3.6.9. 

> Ubuntu 22.04 was also attempted, but later abandoned due to lack of support for gcc-8, g++8 and clang-8 required by CUDA 10.2 in r32.7.1


## Docker buildx for ARM64 platform (for AMD64 systems)

Run the following command on an AMD64 computer to setup buildx to build arm64 docker containers:
```bash
docker buildx create --use --driver-opt network=host --name MultiPlatform --platform linux/arm64
```

## Docker container list

<details> 
<summary> <h3> Jetson Ubuntu Foxy Base Image </h3> </summary>

- Size is about 822 MB
- Contains,
    * Python 3.8.10

### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-base:r32.7.1
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f base-images/foxy.Dockerfile -t foxy-base:r32.7.1 .
```

### Start

Start the docker container
```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-base:r32.7.1 bash
```
<br>

</details>

<details> 
<summary> <h3> Jetson Ubuntu Foxy Minimal Image </h3> </summary>

- Size is about 1.11GB
- Contains,
    * Python 3.8.10
    * GCC-8, G++-8 (for building CUDA 10.2 related applications)
    * build-essential package (g++-9, gcc-9, make, dpkg-dev, libc6-dev)

### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-minimal:r32.7.1
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f test-images/foxy_test.Dockerfile -t foxy-minimal:r32.7.1 .
```

### Start

Start the docker container
```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-minimal:r32.7.1 bash
```

### Test

Run the following commands inside the docker container to test the nvcc and other jetson nano specific functionality
```bash
/usr/local/cuda-10.2/bin/cuda-install-samples-10.2.sh .
cd /NVIDIA_CUDA-10.2_Samples/1_Utilities/deviceQuery
make clean
make HOST_COMPILER=/usr/bin/g++-8
./deviceQuery
```
<br>
</details>

<details> 
<summary> <h3> Jetson ROS Humble Core Image </h3> </summary>
  
- Size is about 1.71GB
- Contains,
    * Python 3.8.10
    * build-essential package (g++-9, gcc-9, make, dpkg-dev, libc6-dev)
    * ROS Humble [Core packages](https://www.ros.org/reps/rep-2001.html#id23)
  
### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-ros:humble-core-r32.7.1
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f ros-images/humble_core.Dockerfile -t foxy-ros:humble-core-r32.7.1 .
```

or build with cache locally and push when image compilation can be slow on github actions and exceeds 6rs

```bash
docker buildx build --push \
                    --platform linux/arm64 \
                    --cache-from=type=registry,ref=ghcr.io/kalanaratnayake/foxy-ros:humble-ros-core-buildcache \
                    --cache-to=type=registry,ref=ghcr.io/kalanaratnayake/foxy-ros:humble-ros-core-buildcache,mode=max  \
                    -f ros-images/humble_core.Dockerfile  \
                    -t ghcr.io/kalanaratnayake/foxy-ros:humble-core-r32.7.1 .
```

### Start

Start the docker container

```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-ros:humble-core-r32.7.1 bash
```

### Test

Run the following commands inside the docker container to confirm that the container is working properly
```bash
ros2 run demo_nodes_cpp talker
```

Run the following commands on another instance of ros container or another Computer/Jetson device installed with ROS humble to check 
connectivity over host network and discoverability (while the above command is running).
```bash
ros2 run demo_nodes_py listener
```

<br>

</details>

<details> 
<summary> <h3> Jetson ROS Humble Base Image </h3> </summary>

- Size is about 1.76GB
- Contains,
    * Python 3.8.10
    * build-essential package (g++-9, gcc-9, make, dpkg-dev, libc6-dev)
    * ROS Humble [Base packages](https://www.ros.org/reps/rep-2001.html#id24)
  
### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-ros:humble-base-r32.7.1
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f ros-images/humble_base.Dockerfile -t foxy-ros:humble-base-r32.7.1 .
```

or build with cache locally and push when image compilation can be slow on github actions and exceeds 6rs

```bash
docker buildx build --push \
                    --platform linux/arm64 \
                    --cache-from=type=registry,ref=ghcr.io/kalanaratnayake/foxy-ros:humble-ros-base-buildcache \
                    --cache-to=type=registry,ref=ghcr.io/kalanaratnayake/foxy-ros:humble-ros-base-buildcache,mode=max  \
                    -f ros-images/humble_base.Dockerfile  \
                    -t ghcr.io/kalanaratnayake/foxy-ros:humble-base-r32.7.1 .
```

### Start

Start the docker container
```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-ros:humble-base-r32.7.1 bash
```

### Test

Run the following commands inside the docker container to confirm that the container is working properly.
```bash
ros2 run demo_nodes_cpp talker
```

Run the following commands on another instance of ros container or another Computer/Jetson device installed with ROS humble to check 
connectivity over host network and discoverability (while the above command is running).
```bash
ros2 run demo_nodes_py listener
```

<br>
</details>

<details> 
<summary> <h3> Jetson Ubuntu Foxy Pytorch 1.13 Image </h3> </summary>
  
- Size is about 1.83GB
- Contains,
    * Python 3.8.10
    * PyTorch 1.13.0
    * TorchVision 0.14.0
  
### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-pytorch:1-13-r32.7.1
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f pytorch-images/foxy_pytorch_1_13.Dockerfile -t foxy-pytorch:1-13-r32.7.1 .
```

### Start

Start the docker container

```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-pytorch:1-13-r32.7.1 bash
```

### Test

Run the following commands inside the docker container to confirm that the container is working properly.
```bash
python3 -c "import torch; print(torch.__version__)"
python3 -c "import torchvision; print(torchvision.__version__)"
```

<br>

</details>

<details> 
<summary> <h3> Jetson Ubuntu Foxy Pytorch 1.13 with TensorRT Image </h3> </summary>
  
- Size is about 1.83GB
- Contains,
    * Python 3.8.10
    * PyTorch 1.13.0
    * TorchVision 0.14.0
  
### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-pytorch:1-13-tensorrt-j-nano
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f pytorch-images/foxy_pytorch_1_13.Dockerfile -t foxy-pytorch:1-13-tensorrt-j-nano .
```

### Start

Start the docker container

```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-pytorch:1-13-tensorrt-j-nano bash
```

### Test

Run the following commands inside the docker container to confirm that the container is working properly.
```bash
python3 -c "import torch; print(torch.__version__)"
python3 -c "import torchvision; print(torchvision.__version__)"
python3 -c "import tensorrt as trt; print(trt.__version__)"
dpkg -l | grep TensorRT
```

<br>

</details>

<details> 
<summary> <h3> Jetson Ubuntu Foxy Humble Core Pytorch 1.13 Image </h3> </summary>
  
- Size is about 3.05GB
- Contains,
    * Python 3.8
    * PyTorch 1.13.0
    * TorchVision 0.14.0
    * ROS Humble [Core packages](https://www.ros.org/reps/rep-2001.html#id23)
  
### Pull or Build

Pull the docker container
```bash
docker pull ghcr.io/kalanaratnayake/foxy-ros-pytorch:1-13-humble-core-r32.7.1
```

Build the docker container
```bash
docker buildx build --load --platform linux/arm64 -f ros-pytorch-images/humble_core_pytorch_1_13.Dockerfile -t foxy-ros-pytorch:1-13-humble-core-r32.7.1 .
```

### Start

Start the docker container

```bash
docker run --rm -it --runtime nvidia --network host --gpus all -e DISPLAY ghcr.io/kalanaratnayake/foxy-ros-pytorch:1-13-humble-core-r32.7.1 bash
```

### Test

Run the following commands inside the docker container to confirm that the container is working properly.
```bash
python3 -c "import torch; print(torch.__version__)"
python3 -c "import torchvision; print(torchvision.__version__)"
```

Run the following commands inside the docker container to confirm that the container is working properly.
```bash
ros2 run demo_nodes_cpp talker
```

Run the following commands on another instance of ros container or another Computer/Jetson device installed with ROS humble to check 
connectivity over host network and discoverability (while the above command is running).
```bash
ros2 run demo_nodes_py listener
```

<br>

</details>


# Jetson Nano with ROS2

## Setup

## System Setup Comparison

### Power Supply

- 🔌 **Micro USB Power Supply:** Provides 5V and up to 2A (10W maximum). This power configuration is adequate for basic peripherals such as a keyboard, mouse, and a small camera.
- 🔋 **DC Barrel Jack Power Supply:** Provides 5V and up to 4A (20W maximum). This option is recommended for scenarios involving intensive tasks such as running Neural Networks or using depth cameras, as it ensures enhanced power stability and reliability.

### Configuration Overview

This section details various configurations of Ubuntu and ROS2, tested with and without a graphical user interface (GUI), as well as with and without Docker. The objective is to identify the most stable setup that supports the latest ROS version and optimizes the performance of the Jetson Nano.

- 🖥️ **GUI Availability:** The "GUI" column specifies whether a graphical user interface is present in the configuration. Configurations without a GUI were achieved by removing all GUI-related components. For instructions on how to remove the GUI, refer to relevant tutorials.

- 📊 **Idle RAM:** Measurements are provided to evaluate the maximum size of Neural Network models that can be accommodated on the device.

- 🐳 **Docker Configurations:** In setups utilizing Docker, Idle RAM was measured while the base ROS Docker image was operational.

- ⚙️ **Overclocking Settings:** Tests were conducted with the default overclocking settings. For information on customizing overclocking settings, please consult the [overclocking guide](https://qengineering.eu/overclocking-the-jetson-nano.html).



- Docker ROS-Humble-ROS-Base can be installed with the following command:

    ```bash
    docker pull dustynv/ros:humble-ros-base-l4t-r32.7.1
    ```

<br>

| Ubuntu | Jetpack | CUDA | ROS | GUI | Docker | CPU / GPU Frequency | Idle RAM (GB) | Tutorial |
|---	|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| [20.04](https://github.com/Qengineering/Jetson-Nano-Ubuntu-20-image?tab=readme-ov-file#bare-image) | 4.6.2 | 10.2 |[Humble](https://hub.docker.com/layers/dustynv/ros/humble-ros-base-l4t-r32.7.1/images/sha256-833447d4c81735c71cd61587b9cd61275cf7158f44bec074a135e6f3e662187a?context=explore) | Yes	| Yes | 1900Mz / 998Mz | 1.3 / 3.9 | Docker Desktop Image (see tutorial link)  |
| [20.04](https://github.com/Qengineering/Jetson-Nano-Ubuntu-20-image?tab=readme-ov-file#bare-image) | 4.6.2 | 10.2  |[Humble](https://hub.docker.com/layers/dustynv/ros/humble-ros-base-l4t-r32.7.1/images/sha256-833447d4c81735c71cd61587b9cd61275cf7158f44bec074a135e6f3e662187a?context=explore)	| No | Yes | 1900Mz / 998Mz | 0.44 / 3.9 | Docker No Desktop Image (see tutorial link)  |
| [20.04](https://github.com/Qengineering/Jetson-Nano-Ubuntu-20-image?tab=readme-ov-file#bare-image) | 4.6.2 | 10.2  |Foxy | Yes | No | 1900Mz / 998Mz | 1.2 / 3.9 | Foxy No Desktop Image (see tutorial link) |
| [20.04](https://github.com/Qengineering/Jetson-Nano-Ubuntu-20-image?tab=readme-ov-file#bare-image) | 4.6.2 | 10.2  |Foxy | No	| No 	| 1900Mz / 998Mz | 0.40 / 3.9 | Foxy No Desktop No Docker Image (see tutorial link) |
| [18.04](https://developer.nvidia.com/embedded/learn/get-started-jetson-nano-devkit#write)| 4.6.4 | 10.2  | [Humble](https://hub.docker.com/layers/dustynv/ros/humble-ros-base-l4t-r32.7.1/images/sha256-833447d4c81735c71cd61587b9cd61275cf7158f44bec074a135e6f3e662187a?context=explore) | Yes | Yes | 1479Mz / 920Mz | Really Slow | Not Successful | Ubuntu 18.04 Desktop Image (see tutorial link) |
| [18.04](https://developer.nvidia.com/embedded/learn/get-started-jetson-nano-devkit#write)| 4.6.4 | 10.2  | [Humble](https://hub.docker.com/layers/dustynv/ros/humble-ros-base-l4t-r32.7.1/images/sha256-833447d4c81735c71cd61587b9cd61275cf7158f44bec074a135e6f3e662187a?context=explore)	| No | Yes | 1479Mz / 920Mz | Really slow | Not Successful |


# Jetson ROS2 with YOLO 

## Docker Usage by adding to compose.yml file

To use GPU with docker while on AMD64 systems, install [nvidia-container-toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html) with given instructions.

### Supported platforms

| System      | ROS Version | Value for `image`                               | Value for `device`  | Size    | file  |
| :---        | :---        | :---                                            |  :---               | :---:   | :---: |
| AMD64       | Humble      | ghcr.io/kalanaratnayake/yolo-ros:humble         | `cpu`, `0`, `0,1,2` | 5.64 GB | docker/compose.amd64.yaml |
| Jetson Nano | Humble      | ghcr.io/kalanaratnayake/yolo-ros:humble-j-nano  | `cpu`, `0`          | 3.29GB  | docker/compose.jnano.yaml |

## Docker Usage with this repository

Clone this reposiotory

```bash
mkdir -p yolo_ws/src && cd yolo_ws/src
git clone https://github.com/PiotrG1996/jetson-installation.git && cd jetson-ROS-YOLO
cd ..
```

<details> 
<summary> <h3> on AMD64 </h3> </summary>

Pull the Docker image and start compose (No need to run `docker compose build`)
```bash
cd src/yolo_ros/docker
docker compose -f compose.amd64.yaml pull
docker compose -f compose.amd64.yaml up
```

To clean the system,
```bash
cd src/yolo_ros/docker
docker compose -f compose.amd64.yaml down
docker volume rm docker_yolo
```
</details>

<details> 
<summary> <h3> on JetsonNano </h3> </summary>

Pull the Docker image and start compose (No need to run `docker compose build`)
```bash
cd src/yolo_ros/docker
docker compose -f compose.jnano.yaml pull
docker compose -f compose.jnano.yaml up
```

To clean the system,
```bash
cd src/yolo_ros/docker
docker compose -f compose.jnano.yaml down
docker volume rm docker_yolo
```
</details>

<br>

## Native Usage

Clone this repository with and install dependencies.

```bash
git clone https://github.com/PiotrG1996/jetson-installation/jetson-ROS-YOLO.git
cd jetson-ROS-YOLO
pip3 install -r requirements.txt
```

### Build the package

If required, edit the parameters at `config/yolo_ros_params.yaml' and then at the workspace root run,
```bash
colcon build
```
### Start the system

To use the launch file, run,

```bash
source ./install/setup.bash
ros2 launch yolo_ros yolo.launch.py
```

<br>
<br>

## Parameter decription

| ROS Parameter           | Docker ENV parameter    | Default Value               | Description |
| :---                    | :---                    | :---:                       | :---        |
| yolo_model              | YOLO_MODEL              | `yolov9t.pt`                | Model to be used. see [1] for default models and [2] for custom models |
| subscribe_depth         | SUBSCRIBE_DEPTH         | `True`                      | Whether to subscribe to depth image or not. Use if having a depth camera. A ApproximateTimeSynchronizer is used to sync RGB and Depth images |
| input_rgb_topic         | INPUT_RGB_TOPIC         | `/camera/color/image_raw`   | Topic to subscribe for RGB image. Accepts `sensor_msgs/Image` |
| input_depth_topic       | INPUT_DEPTH_TOPIC       | `/camera/depth/points`      | Topic to subscribe for Depth image. Accepts `sensor_msgs/Image` |
| publish_detection_image | PUBLISH_ANNOTATED_IMAGE | `False`                     | Whether to publish annotated image, increases callback execution time when set to `True` |
| annotated_topic         | ANNOTATED_TOPIC         | `/yolo_ros/annotated_image` | Topic for publishing annotated images uses `sensor_msgs/Image` |
| detailed_topic          | DETAILED_TOPIC          | `/yolo_ros/detection_result`| Topic for publishing detailed results uses `yolo_ros_msgs/YoloResult` |
| threshold               | THRESHOLD               | `0.25`                      | Confidence threshold for predictions |
| device                  | DEVICE                  | `'0'`                       | `cpu` for CPU, `0` for gpu, `0,1,2,3` if there are multiple GPUs |

> [!NOTE]
> If the model is available at [ultralytics models](https://docs.ultralytics.com/models/), It will be downloaded from the cloud at the startup. We are using docker volumes to maintain downloaded weights so that weights are not downloaded at each startup.

> [!TIP]
> Uncomment the commented out `YOLO_MODEL` parameter line and give the custom model weight file's name as `YOLO_MODEL` parameter. Uncomment the docker bind entry that to direct to the `weights` folder and comment the docker volume entry for yolo. Copy the custom weights to the `weights` folder.

## Latency description

Here is a summary of whether latest models work with yolo_ros node (in docker) on various platforms and the time it takes to execute a single interation of `YoloROS.image_callback` function. Values are measured as an average of 100 executions of the function and Input is a 640x480 RGB image at 30 fps.

### Performance Metrics

| Model        |  Jetson Nano (ms)  | Jetson Nano (FPS) |
| :----------- | ----------------: | -----------------: |
| `yolov10x.pt` | 975 ms           | 1.03 FPS          |
| `yolov10l.pt` | 800 ms           | 1.25 FPS          |
| `yolov10b.pt` | 750 ms           | 1.33 FPS          |
| `yolov10m.pt` | 650 ms           | 1.54 FPS          |
| `yolov10s.pt` | 210 ms           | 4.76 FPS          |
| `yolov10n.pt` | 140 ms           | 7.14 FPS          |
| `yolov9e.pt`  | 1600 ms          | 0.62 FPS          |
| `yolov9c.pt`  | 700 ms           | 1.43 FPS          |
| `yolov9m.pt`  | 500 ms           | 2.00 FPS          |
| `yolov9s.pt`  | 300 ms           | 3.33 FPS          |
| `yolov9t.pt`  | 180 ms           | 5.56 FPS          |
| `yolov8x.pt`  | 2000 ms          | 0.50 FPS          |
| `yolov8l.pt`  | 1200 ms          | 0.83 FPS          |
| `yolov8m.pt`  | 700 ms           | 1.43 FPS          |
| `yolov8s.pt`  | 300 ms           | 3.33 FPS          |
| `yolov8n.pt`  | 140 ms           | 7.14 FPS          |


## 🛠️ Known Issues and Fixes

### Build Errors
| Error | Cause | Solution |
|-------|-------|----------|
| `just: error: ...` | Invalid Justfile syntax | Run `just --list` to verify syntax |
| `podman: cannot connect to host` | Podman VM not running | Run `podman machine start` (Linux) or `colima start --podman` (macOS) |
| `just build-jetson-image: unsupported board` | Invalid board name | Use: `jetson-nano`, `jetson-nano-2gb`, `jetson-orin-nano`, `jetson-agx-xavier`, `jetson-xavier-nx` |
| `l4t version not provided` | L4T version required for Orin/Xavier/NX | Add `-l 35` or `-l 36` to your command |
| `device argument required` | Device required for Orin/Xavier/NX | Add `-d SD` or `-d USB` for Orin/Xavier/NX |
| `Image size warning` | Image too small for device | Respond 'y' to continue or use a larger SD card |

### Flash Errors
| Error | Cause | Solution |
|-------|-------|----------|
| `permission denied` | Not running as root | Use `sudo just flash-jetson-image jetson.img /dev/sdb` |
| `device contains a partition table` | SD card already partitioned | Use `diskutil unmountDisk` (macOS) or unmount partitions |
| `first sector mismatch` | Image corrupted or wrong image | Re-flash the image or verify checksum |
| `no space left on device` | SD card too small | Use a larger SD card (minimum 8GB recommended) |

### Post-Flash Issues
| Issue | Cause | Solution |
|-------|-------|----------|
| `SSH connection refused` | Jetson not powered on or network issue | Verify Jetson is powered on, same network, run `ip addr show` |
| `Permission denied (publickey,gssapi-with-mic)` | SSH key not set up | Use password: `jetson` or set up key-based SSH |
| `Network unreachable` | Network not configured | Run `just validate-image jetson.img` to check network config |
| `ROS 2 not working` | ROS 2 not installed or configured | Run `ros2 doctor` or reinstall ROS 2 packages |

### L4T Compatibility Issues
| Issue | Cause | Solution |
|-------|-------|----------|
| `Orin Nano L4T 36.x requires firmware update` | Latest L4T version | Update firmware following NVIDIA guidelines |
| `Nano only supports L4T 32.x` | Hardware limitation | Nano only supports L4T 32.x series |
| `Orin Nano on USB 3.0` | Requires proper USB 3.0 cable/port | Use a proper USB 3.0 cable and port |
| `Overclocking instability` | unstable clock speeds | Revert to default clock speeds, ensure adequate power supply |

### Documentation Issues
| Issue | Cause | Solution |
|-------|-------|----------|
| `Unable to find section` | Outdated README | Run `just --list` to see current targets |
| `Command not found` | Outdated Justfile | Run `just --update` or reinstall |
| `Permission denied` | Insufficient user permissions | Use `sudo` for flashing and system operations |

For additional help, check the [GitHub Issues](https://github.com/PiotrG1996/jetson-installation/issues) page or consult the [NVIDIA Jetson documentation](https://developer.nvidia.com/embedded/jetson).


### YOLO Model Selection

Choose models based on your FPS requirements:

| Model | Jetson Nano (ms) | FPS | Recommended Use |
|-------|-----------------|-----|-----------------|
| `yolov10n.pt` | 140 ms | **7.14 FPS** | Real-time applications |
| `yolov9t.pt` | 180 ms | 5.56 FPS | Balanced performance |
| `yolov9s.pt` | 300 ms | 3.33 FPS | Better accuracy needed |
| `yolov8n.pt` | 140 ms | 7.14 FPS | Alternative fast model |

### Power and Clock Settings

**For maximum performance:**

```bash
# Set to maximum performance mode
sudo nvpmodel -m 0  # X mode (maximum performance)

# Reset to default
sudo nvpmodel -m 1  # Default mode
```

### Docker Resource Limits

If running YOLO in Docker with performance issues:

```bash
# Increase GPU memory allocation
docker run --runtime nvidia -e YOLO_MODEL=yolov10n.pt \
  --gpus '"deviceid=0,limit=10240,memoryPoolSize=0"' \
  yolo-ros:humble-j-nano
```

### Reducing Idle RAM

Configurations with lower idle RAM (for larger models):

| Configuration | Idle RAM (GB) | Notes |
|--------------|---------------|-------|
| GUI + Docker | 3.9 GB | Full features |
| No GUI + Docker | 3.9 GB | Same RAM, no display |
| No GUI + No Docker | 0.40 GB | Maximum model space |
| Minimal image | varies | Depends on rootfs size |

1. **Navigate to the Jetson Copilot directory:**
    ```bash
    cd jetson-copilot
## 🔋 Power Optimization

### Power Supply Recommendations

| Use Case | Power Supply | Specifications |
|----------|--------------|----------------|
| Basic peripherals (keyboard, mouse, camera) | Micro USB | 5V, up to 2A (10W max) |
| Neural Networks, depth cameras | DC Barrel Jack | 5V, up to 4A (20W max) **recommended** |
| Orin Nano intensive tasks | DC Barrel Jack | 5V, up to 4A (20W max) |

### Overclocking (Advanced)

For temporary performance boost:

```bash
# Check current overclock status
# Visit: https://qengineering.eu/overclocking-the-jetson-nano.html

# Monitor temperature
watch -n 1 vcgencmd measure_temp

# Safe temperature range: <80°C under load
# Reduce clock speeds if exceeding 85°C
```

### Runtime Power Management

```bash
# Check current power mode
cat /proc/po30_power_mode

# Set power mode (0 = max performance, 1 = default)
sudo pm-gtk-sleep-disabled true

# Enable aggressive power saving
echo powersave | sudo tee /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
```
    ```

2. **Launch Jetson Copilot:**
    ```bash
    ./launch_jetson_copilot.sh
    ```

This command will start a Docker container, which will then start an Ollama server and a Streamlit app inside the container. The console will display a URL for accessing the web app hosted on your Jetson device.

3. **Open the web app:**
    - On your Jetson device: Open [Local URL](http://localhost:8501) in your web browser.
    - On a PC connected to the same network as your Jetson: Access the [Network URL](http://10.110.50.252:8501).

## 🚀 First Boot Checklist

After flashing your Jetson image, verify these items:

### [ ] 1. Basic System Info
```bash
# Log in: username: jetson, password: jetson

# Check L4T version
cat /etc/nv_tegra_release

# Check Ubuntu version
lsb_release -a

# Verify GPU is accessible
sudo /usr/local/cuda/bin/nvidia-smi

# Check CPU cores
nproc
```

### [ ] 2. Network Connectivity
```bash
# Test internet
ping -c 4 google.com

# Check IP address
ip addr show

# Test SSH (if enabled)
ssh jetson@<jetson-ip>
```

### [ ] 3. User Account
```bash
# Verify jetson user exists
id jetson

# Test sudo access
sudo echo "Sudo works"

# Check groups
groups jetson
```

### [ ] 4. ROS2 (if applicable)
```bash
# Source ROS2
source /opt/ros/humble/install/setup.bash

## 🔗 SSH into your Jetson

### After First Boot

1. **Find Jetson IP address:**
   ```bash
   # On Jetson itself
   ip addr show
   
   # Or check your router's connected devices
   # Or use: nmap -sn 192.168.1.0/24
   ```

2. **SSH using password:**
   ```bash
   ssh jetson@192.168.1.xxx
   ```
   Password: `jetson`

3. **SSH using key-based authentication** (more secure):

   **Generate local key (if you don't have one):**
   ```bash
   ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
   ```

   **Copy key to Jetson:**
   ```bash
   ssh-copy-id -i ~/.ssh/id_rsa.pub jetson@192.168.1.xxx
   ```

   **Test key-based SSH:**
   ```bash
   ssh jetson@192.168.1.xxx
   # No password prompt should appear
   ```

4. **Disable password SSH (optional, after key setup):**
   ```bash
   # On Jetson, edit ssh config
   sudo nano /etc/ssh/sshd_config
   
   # Set PasswordAuthentication no
   # Restart SSH: sudo systemctl restart ssh
   ```

### Troubleshooting SSH

| Issue | Solution |
|-------|----------|
## 📡 Headless WiFi Setup

### Configuration Without Monitor/Keyboard

Edit the netplan configuration (already included in images):

```bash
# Edit the netplan config
sudo nano /etc/netplan/01-netcfg.yaml
```

### WiFi Configuration Options

**Option A: DHCP with DNS override** (included by default):
```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      dhcp4: true
  wifis:
    wlan0:
      dhcp4: true
      dhcp4-overrides:
        use-dns: no
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]  # Google DNS
```

**Option B: Static IP with WiFi**:
```yaml
network:
  version: 2
  renderer: networkd
  wifis:
    wlan0:
      dhcp4: no
      addresses: [192.168.1.100/24]  # Your static IP
      gateway4: 192.168.1.1  # Your router IP
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
      access-points:
        YourWiFiName:
          password: YourWiFiPassword
```

### Apply WiFi Configuration

```bash
# Apply the new configuration
sudo netplan apply

# Verify wireless is up
ip link show wlan0

# Test connectivity
ping -c 4 google.com
```

### Headless Setup Steps

1. **Prepare SD card** with Jetson image (as normal)
2. **Insert SD card into Jetson**
3. **Connect power** to Jetson
4. **Connect Ethernet** OR configure WiFi as above
5. **Wait 2-3 minutes** for boot and services to start
6. **Find IP address** (see SSH section above)
7. **SSH into Jetson**: `ssh jetson@<IP>`

### WiFi Troubleshooting

| Issue | Solution |
|-------|----------|
| `wireless interface not found` | Verify `wlan0` exists: `ip link show` |
| `Authentication failed` | Check WiFi password is correct |
| `No DHCP offer` | Move closer to router, check router settings |
| `DNS resolution fails` | Ensure nameservers are configured in netplan |
| `WiFi drops frequently` | Try 5GHz band, or move router closer |

### WiFi Best Practices

- **2.4GHz** better range, more interference
- **5GHz** less interference, shorter range
- **Static IP** recommended for server/static use
- **DHCP** easier for temporary/moving setups
- **Keep netplan.yaml** backed up before changes
- **Use `sudo netplan try`** to test config with timeout (5s default)
| `Connection refused` | Verify Jetson is powered on and on same network |
| `Permission denied (publickey,password)` | Check password is `jetson`, or key is setup correctly |
| `Host key verification failed` | Run `ssh-keygen -R 192.168.1.xxx` then reconnect |
| `Connection timed out` | Check firewall, ensure port 22 is open |
# Test ROS2 demo
ros2 run demo_nodes_cpp talker

# Test listener on another terminal
ros2 run demo_nodes_py listener
```

### [ ] 4. Docker (if applicable)
```bash
# Test Docker runs
docker run --rm -it --runtime nvidia --network host \
  ghcr.io/kalanaratnayake/foxy-base:r32.7.1 bash

# Verify GPU in container
nvidia-smi
```

### [ ] 5. YOLO (if applicable)
```bash
# Test YOLO model loads
ros2 launch yolo_ros yolo.launch.py

# Check model FPS (run 100 iterations, average)
# Refer to Performance Metrics section in README
```
#### Note
- An internet connection is required on the Jetson device during the first launch to pull the container image and download the default LLM and embedding model.
- The first time you access the web UI, it will download the default LLM (Llama3) and the embedding model (mxbai-embed-large).

#### Tips
- On Ubuntu Desktop, a frameless Chromium window will pop up to access the web app, making it look like an independent application. Ensure to close this window manually if you stop the container from the console, as it won’t automatically close Chromium.

## 📖 How to Use Jetson Copilot

###  Interact with the Plain Llama3 (8 billion parameters)

By default, Jetson Copilot uses the Llama3 (8b) model as the default LLM. You can interact with this model without enabling the RAG (Retrieve and Generate) feature.

### 1. Ask Jetson-Related Questions Using Pre-Built Index

1. On the side panel, toggle "Use RAG" to enable the RAG pipeline.
2. Select a custom knowledge/index from the "Index" dropdown.

A pre-built index "_L4T_README" is available and includes all README text files from the "L4T-README" folder on your Jetson device.

To access the L4T-README folder:
    ```bash
    udisksctl mount -b /dev/disk/by-label/L4T-README
    ```

You can ask questions related to Jetson specifics, such as:
- What IP address does Jetson get assigned when connected to a PC via a USB cable in USB Device Mode?

### 2. Build Your Own Index Based on Your Documents

1. Create a directory under `Documents` to store your documents:
    ```bash
    cd jetson-copilot
    mkdir Documents/Jetson-Orin-Nano
    cd Documents/Jetson-Orin-Nano
    wget https://developer.nvidia.com/downloads/assets/embedded/secure/jetson/orin_nano/docs/jetson_orin_nano_devkit_carrier_board_specification_sp.pdf
    ```

2. In the web UI, open the side bar, toggle "Use RAG," and click "➕ Build a new index" to open the "Build Index" page.

3. Name your index (e.g., "JON Carrier Board") and specify the path for the index directory.

4. Select the directory you created (e.g., `/opt/jetson_copilot/Documents/Jetson-Orin-Nano`) or enter URLs for online documents if needed.

5. Ensure that `mxbai-embed-large` is selected for the embedding model. Note that OpenAI embedding models are not well-supported and may require additional testing.

6. Click "Build Index" and monitor the progress in the status container. Once completed, you can select your newly built index from the home screen.

### 3. Test Different LLM or Embedding Models

*This section is TODO and will be updated with instructions for testing different LLMs and embedding models.*

## 🏗️ Development

Developing your Streamlit-based web app is straightforward:

1. Enable automatic updates of the app every time you change the source code by selecting "Always rerun" in the web UI.

2. For more fundamental changes, manually run the Streamlit app inside the container:
    ```bash
    cd jetson-copilot
    ./launch_dev.sh
    ```

    Once inside the container:
    ```bash
    streamlit run app.py
    ```

## 🧱 Directory Structure

Here's an overview of the directory structure:


```bash
└── jetson-copilot
    ├── launch_jetson_copilot.sh
    ├── setup_environment.sh
    ├── Documents 
    │   └── your_abc_docs
    ├── Indexes
    │   ├── _L4T_README
    │   └── your_abc_index
    ├── logs
    │   ├── container.log
    │   └── ollama.log
    ├── ollama_models
    └── Streamlit_app
        ├── app.py
        ├── build_index.py
        └── download_model.py
```

## References
Here are the references and resources used in the project:

1. Qengineering - [Link to GitHub](https://github.com/Qengineering/Jetson-Nano-Ubuntu-20-image)
2. Pythops - [Link to GitHub](https://github.com/pythops/jetson-image)

# 🍎 Building Jetson Images on macOS

Building Jetson images on macOS requires additional setup because `podman` cannot run natively on macOS — it needs a Linux VM to host containers. This guide walks you through setting up **colima** (a lightweight VM manager) with **podman** on macOS.

## Prerequisites

Install the required tools using Homebrew:

```bash
brew install colima podman just jq qemu
```

Or use the Justfile target:

```bash
just macos-setup
```

## Starting Colima VM

Colima provides a Linux VM with ARM64 emulation, which is required for building Jetson ARM64 images:

```bash
# Start colima with ARM64 architecture and podman support
just macos-start

# Or manually:
colima start --runtime containerd --arch aarch64 --cpu 4 --memory 8 --disk 100

# Verify colima is running
just macos-status

# Or manually:
colima status
```

Expected output should show colima as **Running** with architecture **aarch64**.

## Building the Image

Once colima is running, you can build images exactly as on Linux:

```bash
# 1. Build root filesystem
just build-rootfs-22_04

# 2. Build image for your board
just build-jetson-nano-revision300
# or
just build-jetson-orin-nano-usb36
# or
just build-jetson-agx-xavier-sd35

# 3. Complete workflow (recommended)
just quick-build-nano-rev300-macos
# or
just quick-build-orin-nano-usb36-macos
```

## Flashing the Image on macOS

On macOS, block devices are named `/dev/diskX` instead of `/dev/mmcblk0`. Use the macOS flash script:

```bash
# List available disks
diskutil list

# Flash the image (replace /dev/disk2 with your actual SD card device)
just flash-jetson-image-macos jetson.img /dev/disk2

# Or use convenience targets
just flash-nano-sd-macos       # Uses /dev/disk2
just flash-nano-usb-macos      # Uses /dev/disk3
```

⚠️ **Warning**: Double-check the device identifier with `diskutil list` before flashing. Flashing the wrong disk will erase all data on that disk.

## Stopping Colima

When you're done building:

```bash
just macos-stop

# Or manually:
colima stop
```

## Troubleshooting macOS Issues

| Issue | Cause | Fix |
|-------|-------|-----|
| `colima: command not found` | Colima not installed | `brew install colima` |
| `colima is not running` | VM not started | `colima start --runtime containerd --arch aarch64` |
| `podman: connection refused` | Colima VM stopped or not configured | Restart colima: `colima start` |
| `vfkit exited unexpectedly` | Podman VM conflict | Stop podman machine: `podman machine stop`, use colima instead |
| `ARM64 emulation slow` | QEMU emulation overhead | Allocate more CPUs/memory to colima: `--cpu 8 --memory 16` |
| Disk shows as "in use" | Volume mounted by macOS | Eject first: `diskutil eject /dev/diskX` |

## Complete macOS Workflow Example

```bash
# One-time setup
just macos-setup
just macos-start

# Build image
just quick-build-nano-rev300-macos

# Flash to SD card
diskutil list                                    # Find your disk (e.g., /dev/disk2)
just flash-jetson-image-macos jetson.img /dev/disk2

# Cleanup when done
just macos-stop
```

## Why Colima Instead of Podman Machine?

| Feature | Podman Machine | Colima |
|---------|---------------|--------|
| VM Provider | AppleHV (vfkit) | AppleHV / QEMU |
| Stability on macOS | ⚠️ Known issues (vfkit exit code 1) | ✅ More stable |
| ARM64 Emulation | Manual setup | Built-in with `--arch aarch64` |
| Container Runtime | Podman | Docker/Containerd + Podman |
| Resource Configuration | Limited | Flexible (CPU, memory, disk) |

Colima is recommended for macOS Jetson builds because it provides reliable ARM64 emulation and works well with podman.

