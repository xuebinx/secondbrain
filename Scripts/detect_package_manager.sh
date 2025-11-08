#!/bin/bash

# Cross-platform package manager detection
# Returns the appropriate package manager command for the current system

detect_package_manager() {
    if command -v brew >/dev/null 2>&1; then
        echo "brew"
    elif command -v apt >/dev/null 2>&1; then
        echo "apt"
    elif command -v yum >/dev/null 2>&1; then
        echo "yum"
    elif command -v dnf >/dev/null 2>&1; then
        echo "dnf"
    elif command -v pacman >/dev/null 2>&1; then
        echo "pacman"
    elif command -v zypper >/dev/null 2>&1; then
        echo "zypper"
    else
        echo "unknown"
    fi
}

get_install_command() {
    local package="$1"
    local pkg_manager=$(detect_package_manager)
    
    case "$pkg_manager" in
        "brew")
            echo "brew install $package"
            ;;
        "apt")
            echo "sudo apt install $package"
            ;;
        "yum")
            echo "sudo yum install $package"
            ;;
        "dnf")
            echo "sudo dnf install $package"
            ;;
        "pacman")
            echo "sudo pacman -S $package"
            ;;
        "zypper")
            echo "sudo zypper install $package"
            ;;
        *)
            echo "Please install $package manually for your system"
            ;;
    esac
}

# If script is called directly, show package manager info
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    echo "Package Manager: $(detect_package_manager)"
    echo "Install jq: $(get_install_command jq)"
fi
