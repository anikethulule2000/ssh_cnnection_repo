#!/bin/bash

# Fixed key directory
KEY_DIR="D:/sources/keys"

read -p "Enter IP Address of the server: " SERVER_IP
read -p "Enter username (e.g., ubuntu, ec2-user): " USERNAME
read -p "Enter your key filename (e.g., my-key.pem or my-key.ppk): " KEY_NAME

# Construct full key path
KEY_PATH="$KEY_DIR/$KEY_NAME"

# Validate key file exists
if [ ! -f "$KEY_PATH" ]; then
    echo "❌ Key file not found at: $KEY_PATH"
    exit 1
fi

# Extract file extension
EXT="${KEY_NAME##*.}"

# Handle based on key type
if [[ "$EXT" == "pem" ]]; then
    echo "🔐 Using PEM key with ssh..."
    chmod 400 "$KEY_PATH"
    ssh -i "$KEY_PATH" "$USERNAME@$SERVER_IP"

elif [[ "$EXT" == "ppk" ]]; then
    echo "🟡 Detected PPK file. Trying PuTTY..."
    if command -v putty >/dev/null 2>&1; then
        putty -ssh "$USERNAME@$SERVER_IP" -i "$KEY_PATH"
    else
        echo "❌ PuTTY not found. Please install PuTTY or convert .ppk to .pem using PuTTYgen."
        exit 1
    fi

else
    echo "❌ Unsupported key file format. Only .pem and .ppk are supported."
    exit 1
fi
