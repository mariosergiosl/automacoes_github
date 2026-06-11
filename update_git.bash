#!/bin/bash
#===============================================================================
#          FILE:  update_git.bash
# 
#         USAGE:  ./update_git.bash [OPTIONS] [commit message]
# 
#   DESCRIPTION:  Generic and portable script to sync local changes with git.
#                 Supports optional hooks (scripts/pre_commit.bash and
#                 scripts/post_push.bash) for custom workflows.
# 
#       OPTIONS:  -h, --help      Display this help message
#                 -v, --version   Display script version
#                 -T, --no-tests  Skip running pre-commit hook (tests)
#  REQUIREMENTS:  git
#          BUGS:  ---
#         NOTES:  Follows Fritz Mehner style guide. No accents/cedilla.
#        AUTHOR:  Mario Luz (ml), mario.mssl@gmail.com
#       COMPANY:  ---
#       VERSION:  4.0.0
#       CREATED:  2026-06-11 16:30:00
#      REVISION:  ---
#===============================================================================

set -e

SCRIPT_VERSION="4.0.0"
PROJECT_ROOT="$(pwd)"
RUN_TESTS=1

# Helper paths
PRE_COMMIT_HOOK="$PROJECT_ROOT/scripts/pre_commit.bash"
POST_PUSH_HOOK="$PROJECT_ROOT/scripts/post_push.bash"

show_help() {
  cat << EOF
Usage: $0 [OPTIONS] [commit message]

Syncs the current git repository with the remote server.

OPTIONS:
  -h, --help      Display this help message
  -v, --version   Display script version
  -T, --no-tests  Skip running pre-commit hook (tests)

Examples:
  $0 "My commit message"
  $0 -m "Fixed critical bug"
  $0
EOF
}

show_version() {
  echo "$0 version $SCRIPT_VERSION"
}

# --- ARGUMENT PARSING ---
commit_message=""

while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help)
      show_help
      exit 0
      ;;
    -v|--version)
      show_version
      exit 0
      ;;
    -T|--no-tests)
      RUN_TESTS=0
      shift
      ;;
    -m)
      commit_message="$2"
      shift 2
      ;;
    *)
      if [[ -z "$commit_message" ]]; then
        commit_message="$1"
      fi
      shift
      ;;
  esac
done

# --- SAFETY CHECK: IS GIT REPO? ---
if ! git rev-parse --is-inside-work-tree &>/dev/null; then
    echo "ERROR: Not inside a git repository."
    exit 1
fi

# --- STEP 1: PRE-COMMIT HOOK (TESTS) ---
if [[ $RUN_TESTS -eq 1 && -f "$PRE_COMMIT_HOOK" ]]; then
    echo ">>> Executing pre-commit hook: $PRE_COMMIT_HOOK"
    bash "$PRE_COMMIT_HOOK"
    if [[ $? -ne 0 ]]; then
        echo "ERROR: Pre-commit hook failed. Aborting."
        exit 1
    fi
else
    echo ">>> Skipping pre-commit hook (not present or disabled)."
fi

# --- STEP 2: GIT SYNC ---
echo ">>> Starting Git Sync..."

if [[ -z $(git status --porcelain) ]]; then
    echo "No local changes detected. Pulling updates..."
    git pull origin main
    git push origin main
    git push origin --tags
else
    if [[ -z "$commit_message" ]]; then
        updated_files=$(git diff --cached --name-only | tr '\n' ' ')
        commit_message="Update: $updated_files"
        if [[ -z "$commit_message" || "$commit_message" == "Update: " ]]; then 
            commit_message="Minor updates"
        fi
    fi

    echo "Staging changes..."
    git add .
    echo "Committing: '$commit_message'"
    git commit -m "$commit_message"

    echo "Pulling remote changes..."
    git pull origin main

    # Check conflicts
    if [[ $(git status --porcelain | grep "^UU" | wc -l) -gt 0 ]]; then
        echo "ERROR: Merge conflicts detected. Resolve them manually."
        exit 1
    fi

    echo "Pushing changes..."
    git push origin main
    git push origin --tags
fi

# --- STEP 3: POST-PUSH HOOK (BUILD / RELEASE) ---
if [[ -f "$POST_PUSH_HOOK" ]]; then
    echo ">>> Executing post-push hook: $POST_PUSH_HOOK"
    bash "$POST_PUSH_HOOK"
    if [[ $? -ne 0 ]]; then
        echo "ERROR: Post-push hook failed."
        exit 1
    fi
fi

echo "================================================================"
echo "   GIT SYNC COMPLETED SUCCESSFULLY"
echo "================================================================"
