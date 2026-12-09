#!/usr/bin/env bash
set -euo pipefail

# Record the container type so later chezmoi runs can render container-specific
# configuration without CHEZMOI_CONTAINER_TYPE having to be set again.

container_type="${CHEZMOI_CONTAINER_TYPE:-}"
if [ -z "$container_type" ]; then
    exit 0
fi

mkdir -p "${HOME}/.config"
printf '%s\n' "$container_type" > "${HOME}/.config/chezmoi-container-type"
