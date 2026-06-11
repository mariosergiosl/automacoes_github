#!/bin/bash
#===============================================================================
#          FILE:  hook_pylint_flake8.bash
#   DESCRIPTION:  Template hook to run Flake8 and Pylint tests.
#===============================================================================
set -e

# Detect directories relative to script position
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo ">>> Running Python Linters (Flake8 & Pylint) in $PROJECT_ROOT"

# Fallback pathing for projects with or without src/
TARGET_DIR="$PROJECT_ROOT/src"
if [[ ! -d "$TARGET_DIR" ]]; then
    TARGET_DIR="$PROJECT_ROOT"
fi

cd "$PROJECT_ROOT"

if command -v flake8 &>/dev/null; then
    echo "Running Flake8..."
    flake8 "$TARGET_DIR"
else
    echo "WARNING: flake8 not found."
fi

if command -v pylint &>/dev/null; then
    echo "Running Pylint..."
    # If a .pylintrc exists, use it. Otherwise run default.
    if [[ -f ".pylintrc" ]]; then
        pylint --rcfile=.pylintrc "$TARGET_DIR"
    else
        pylint "$TARGET_DIR"
    fi
else
    echo "WARNING: pylint not found."
fi
