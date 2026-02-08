#! /bin/bash

source ./install/setup.bash
ros2 run orbslam3 mono src/config/ORBvoc.txt src/config/AutoSlam.yaml
