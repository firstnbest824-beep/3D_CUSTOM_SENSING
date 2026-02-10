#!/bin/bash
SDK_ROOT="$HOME/Android/Sdk"
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-10406996_latest.zip"

echo "Installing Android Command-line Tools..."

# Create directory
mkdir -p "$SDK_ROOT/cmdline-tools"

# Download
echo "Downloading commandlinetools (ver 10406996)..."
if wget --no-check-certificate "$CMDLINE_TOOLS_URL" -O cmdline-tools.zip; then
    echo "Download successful."
else
    echo "Download failed!"
    exit 1
fi

# Extract
echo "Extracting..."
if unzip -q cmdline-tools.zip -d "$SDK_ROOT/cmdline-tools"; then
    echo "Extraction successful."
else
    echo "Extraction failed!"
    exit 1
fi

# Restructure for latest requirement (cmdline-tools/latest/bin)
# The zip extracts a 'cmdline-tools' folder, so we have nested cmdline-tools/cmdline-tools
# We want cmdline-tools/latest
mv "$SDK_ROOT/cmdline-tools/cmdline-tools" "$SDK_ROOT/cmdline-tools/latest"

# Cleanup
rm cmdline-tools.zip

echo "Command-line tools installed at $SDK_ROOT/cmdline-tools/latest"

# Accept Licenses
echo "Accepting licenses..."
yes | ./tools/flutter/bin/flutter doctor --android-licenses

echo "Done!"
