#!/usr/bin/env bash
set -euo pipefail

# Pick a few random-looking names
NAMES=(
    "glitch"
    "voidwalker"
    "toaster"
    "wormhole"
    "biscuit"
    "nebula"
    "ketchup"
    "kazoo"
    "marmot"
    "panther"
    "moonbyte"
    "spectral"
    "thunder"
    "velvet"
    "goosebumps"
    "chaoswave"
    "stardust"
    "synapse"
    "zephyr"
    "yonder"
)

WS_JSON="$(niri msg -j workspaces)"
CURR_IDX="$(echo "$WS_JSON" | jq -r '.[] | select(.is_focused==true) | .idx')"
CURR_NAME="$(echo "$WS_JSON" | jq -r '.[] | select(.idx==env.CURR_IDX|tonumber) | .name // empty' )"

if [ -z "${CURR_NAME:-}" ] || [ "${CURR_NAME}" = "null" ]; then
  RAND_NAME="${NAMES[$RANDOM % ${#NAMES[@]}]}"
  niri msg action set-workspace-name "$RAND_NAME" --workspace "$CURR_IDX"
else
  niri msg action unset-workspace-name --workspace "$CURR_IDX"
fi
