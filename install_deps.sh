#!/bin/bash
echo "Installing Linux dependencies for Flutter..."
sudo apt-get update
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev openjdk-17-jdk
echo "Dependencies installed."
