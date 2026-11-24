#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CLEAN=false
REINSTALL_AGENTS=false
for arg in "$@"; do
    case "$arg" in
        -c|--clean)             CLEAN=true ;;
        -r|--reinstall-agents)  REINSTALL_AGENTS=true ;;
        *) echo "Usage: $(basename "$0") [-c|--clean] [-r|--reinstall-agents]" >&2; exit 1 ;;
    esac
done

NPM_CACHEBUST=stable
if [ "$REINSTALL_AGENTS" = true ]; then
    NPM_CACHEBUST="$(date +%s)"
fi

BUILD_SECRET_FLAGS=()
if [ -n "${GITLAB_API_TOKEN:-}" ]; then
    BUILD_SECRET_FLAGS+=(--secret "id=gitlab_token,env=GITLAB_API_TOKEN")
fi

LOCAL_DOCKERFILE="$HOME/.dockerfile.ia.local"
{
    while IFS= read -r line || [ -n "$line" ]; do
        if [ "$line" = "# IA_DOCKERFILE_LOCAL" ]; then
            if [ -f "$LOCAL_DOCKERFILE" ]; then
                cat "$LOCAL_DOCKERFILE"
                printf '\n'
            fi
        else
            printf '%s\n' "$line"
        fi
    done < Dockerfile
} | docker build \
    -f - \
    "${BUILD_SECRET_FLAGS[@]}" \
    --build-arg UID="$(id -u)" \
    --build-arg GID="$(id -g)" \
    --build-arg NPM_CACHEBUST="$NPM_CACHEBUST" \
    -t ia-sandbox \
    .

if [ "$CLEAN" = true ]; then
    docker image prune -f
    docker builder prune -f
fi
