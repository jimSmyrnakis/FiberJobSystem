#!/bin/bash

# FiberJobSystem initialization script
# This script installs all necessary dependencies for building and testing the fiber library

set -e

echo "================================================"
echo "FiberJobSystem Dependency Installation"
echo "================================================"
echo ""

# Detect OS
if [[ "$OSTYPE" == "linux-gnu"* ]]; then

    if command -v apt-get &> /dev/null; then
        echo "[*] Detected Ubuntu/Debian"
        echo "[*] Updating package lists..."
        sudo apt-get update
        
        echo "[*] Installing build essentials..."
        sudo apt-get install -y build-essential cmake
        
        echo "[*] Installing assembler (nasm)..."
        sudo apt-get install -y nasm
        
        echo "[*] Installing GoogleTest framework..."
        sudo apt-get install -y libgtest-dev
        
        echo "[*] Installing coverage tools..."
        sudo apt-get install -y lcov
        
    
    else
        echo "[ERROR] Unsupported Linux distribution"
        exit 1
    fi
    

else
    echo "[ERROR] Unsupported operating system: $OSTYPE"
    exit 1
fi

echo ""
echo "================================================"
echo "Installation completed successfully!"
echo "================================================"
echo ""
echo "Next steps:"
echo "  1. Build the library:     make"
echo "  2. Run tests:             go to tests folder and run 'make test'"
echo "  3. View coverage:         on tests folder run  'make coverage'"
echo ""
