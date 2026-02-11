#!/bin/bash
# Upgrade Node.js to 20.x
echo "Upgrading Node.js..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
echo "Node.js upgrade complete."
node -v
npm -v
