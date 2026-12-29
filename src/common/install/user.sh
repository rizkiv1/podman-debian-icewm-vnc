#!/usr/bin/env bash
set -e

echo "Creating headless user..."
groupadd --gid 1000 headless
useradd --uid 1000 --gid 1000 --home-dir "$HOME" --no-create-home --shell /bin/bash headless
echo "Successfully created headless user"
