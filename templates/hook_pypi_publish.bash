#!/bin/bash
#===============================================================================
#          FILE:  hook_pypi_publish.bash
#   DESCRIPTION:  Template hook to build and upload Python packages to PyPI.
#===============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BUILD_WORK_DIR="/opt/build_work"
PROJECT_NAME=$(basename "$PROJECT_ROOT")

echo ">>> Building and publishing $PROJECT_NAME to PyPI..."

if ! python3 -c "import twine" &>/dev/null || ! python3 -c "import build" &>/dev/null; then
    echo "Error: build or twine python modules not installed."
    exit 1
fi

# Prepare clean build work directory
if [ ! -d "$BUILD_WORK_DIR" ]; then
    mkdir -p "$BUILD_WORK_DIR"
fi

cd "$PROJECT_ROOT"
rm -rf dist/ build/ *.egg-info

python3 -m build

# Rename hyphen to underscore for PyPI compliance
for f in dist/*.tar.gz; do
    if [ -e "$f" ]; then
        base=$(basename "$f")
        new_name=$(echo "$base" | sed -E 's/^([a-zA-Z0-9]+)-([a-zA-Z0-9]+)/\1_\2/')
        if [ "$base" != "$new_name" ]; then
            mv "$f" "dist/$new_name"
        fi
    fi
done

python3 -m twine upload dist/*
