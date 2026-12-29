#!/usr/bin/env bash
set -e

echo "Installing IceWM..."
# Xtigervnc (installed by tigervnc.sh) already provides the virtual X server, so
# the xorg metapackage and its video drivers are not needed. xinit is installed
# without recommends to avoid pulling in Xorg/xserver.
apt-get install -y --no-install-recommends icewm xinit xauth x11-xserver-utils xfonts-base
echo "Successfully installed IceWM"
