#!/bin/bash

# Check if the plugin directory exists
if [ ! -d "./jetlag_addons" ]; then
    mkdir -p "./jetlag_addons" || { echo "Failed to create jetlag_addons directory"; exit 1; }
fi

zip -r "jetlag_addons.zip" "jetlag_addons" \
    -x "*.git*" \
    -x "*.DS_Store" \
    -x "*node_modules*" \
    -x "*.zip"

if [ $? -eq 0 ]; then
    echo "Successfully created jetlag_addons.zip"
else
    echo "Error creating zip file"
    exit 1
fi
