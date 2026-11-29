#!/bin/bash
# Aether Build Script for Termux (Native ARM64 Android Build)
# Run this script inside Termux

set -e

echo "========================================="
echo "Aether Build Script for Termux"
echo "========================================="

# Check if we're in Termux
if [ ! -d "/data/data/com.termux" ]; then
    echo "ERROR: This script must be run inside Termux on Android"
    exit 1
fi

# Install required packages if not already installed
echo "Installing build dependencies..."
pkg update -y
pkg install -y clang cmake git rust unzip

# Set up environment for Android/bionic build
# Note: Termux uses bionic, which is Android's libc
export ANDROID_NDK_ROOT="/data/data/com.termux/files/usr"
export LIBCLANG_PATH="/data/data/com.termux/files/usr/lib"

# Clone or update the Aether repository
if [ -d "$HOME/aether" ]; then
    echo "Updating existing Aether repository..."
    cd "$HOME/aether"
    if [ -d ".git" ]; then
        git pull
    else
        echo "Not a git repository. Removing old files and cloning fresh..."
        cd ..
        rm -rf aether
        git clone --depth=1 https://github.com/CluvexStudio/Aether.git "$HOME/aether"
        cd "$HOME/aether"
    fi
else
    echo "Cloning Aether repository..."
    git clone --depth=1 https://github.com/CluvexStudio/Aether.git "$HOME/aether"
    cd "$HOME/aether"
fi

# Install Rust target for Android
echo "Installing Rust Android target..."
rustup target add aarch64-linux-android

# Clean previous build artifacts
echo "Cleaning previous build..."
cargo clean

# Build for Android using the Rust cpplib approach
# This avoids needing to compile BoringSSL from source
echo "Building Aether for Android (aarch64-linux-android)..."
BORING_BSSL_RUST_CPPLIB_aarch64_linux_android='static:-bundle=c++' \
cargo build --release --locked --target aarch64-linux-android

# Find the built binary
BINARY_PATH="$HOME/aether/target/aarch64-linux-android/release/aether"

if [ -f "$BINARY_PATH" ]; then
    echo ""
    echo "========================================="
    echo "BUILD SUCCESSFUL!"
    echo "========================================="
    echo "Binary location: $BINARY_PATH"
    echo "Binary size: $(ls -lh "$BINARY_PATH" | awk '{print $5}')"
    
    # Copy to a convenient location
    cp "$BINARY_PATH" "$HOME/aether_android"
    echo "Copied to: $HOME/aether_android"
else
    echo "ERROR: Build failed - binary not found"
    exit 1
fi

echo ""
echo "Done! The binary is at: $HOME/aether_android"
