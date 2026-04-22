#!/bin/bash
# Patched version of rpf.io/install-sd (the sd_install gist by MarcScott).
# Change vs. original: do NOT pre-clone/pin XNNPACK. The original pinned
# XNNPACK to 1c8ee1b68f... and passed -DXNNPACK_DIR, but OnnxStream's
# src/CMakeLists.txt pins XNNPACK to a different commit (5671db05...) and
# onnxstream.cpp calls xnn_run_binary_elementwise_nd, which doesn't exist
# in 1c8ee1b68f. Letting OnnxStream's ExternalProject_Add fetch its own
# XNNPACK keeps the API versions in sync and the build succeeds.

sudo apt update && sudo apt upgrade -y
sudo apt install cmake git-lfs -y
cd /home/$USER

# Clean up any broken state from a previous failed install-sd run.
rm -rf /home/$USER/XNNPACK
rm -rf /home/$USER/OnnxStream/src/build

if [ ! -d /home/$USER/OnnxStream/.git ]; then
  git clone https://github.com/vitoplantamura/OnnxStream.git
fi
cd OnnxStream
cd src
mkdir build
cd build
cmake -DMAX_SPEED=ON ..
cmake --build . --config Release -j2
cd /home/$USER

# Define the content of the first script
script_content='#!/bin/bash

# Ask the user for the prompt
read -p "Enter the prompt: " user_prompt

# Ask the user for the number of steps
read -p "Enter the number of steps: " steps

# Ask the user for the output image file name
read -p "Enter the output image file name: " output_image

# Run the command with the user inputs
./OnnxStream/src/build/sd --turbo --rpi --download A --prompt "$user_prompt" --steps "$steps" --output "$output_image"
'

# Write the content to the first script
echo "$script_content" > run_sd.sh

# Make the first script executable
chmod +x run_sd.sh

# Notify the user
echo "The script run_sd.sh has been created and is executable."
echo "You can run Stable Diffusion by typing ./run_sd.sh from your home directory"
