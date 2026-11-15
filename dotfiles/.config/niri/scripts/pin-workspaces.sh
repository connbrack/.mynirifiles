#!/usr/bin/env bash
# Keep named workspaces ws1-ws5 as the first five workspaces on the primary output.
# Primary = first connected external output (sorted by name), else the laptop panel.

# Names must not be numeric: niri msg treats a numeric --reference as an index.
NAMES=(ws1 ws2 ws3 ws4 ws5)

# Preferred primary outputs, highest priority first. Each entry is either a
# connector name ("DP-2") or "make model serial" as shown by:
#   niri msg --json outputs | jq -r '.[] | "\(.make) \(.model) \(.serial)"'
# The first connected match wins; if none match, falls back to the first
# external output, then the laptop panel.
# This block is re-read from the script on every sync, so edits apply live
# (within ~2 seconds) without restarting. Keep the closing ")" on its own line.
PRIORITY=(
    "Dell Inc. DELL UP3216Q 6XF0D8CR522P" # Work monitor
    "Dell Inc. DELL P2725D 3MK3TC4" # Home monitor
)

SELF=$(readlink -f "$0")

primary_output() {
    eval "$(sed -n '/^PRIORITY=(/,/^)/p' "$SELF")"
    niri msg --json outputs | jq -r --args '
        $ARGS.positional as $prio
        | [to_entries[] | {name: .key, id: "\(.value.make) \(.value.model) \(.value.serial)"}] as $outs
        | ([$prio[] as $p | $outs[] | select(.name == $p or .id == $p) | .name] | first)
          // ([$outs[].name | select(startswith("eDP") | not)] | sort | first)
          // ([$outs[].name] | sort | first)' "${PRIORITY[@]}"
}

sync() {
    local primary ws name i
    primary=$(primary_output)
    [ -n "$primary" ] || return
    ws=$(niri msg --json workspaces)
    for i in "${!NAMES[@]}"; do
        name=${NAMES[$i]}
        read -r out idx < <(jq -r --arg n "$name" '.[] | select(.name == $n) | "\(.output) \(.idx)"' <<<"$ws")
        [ -n "$out" ] || continue
        if [ "$out" != "$primary" ]; then
            niri msg action move-workspace-to-monitor --reference "$name" "$primary"
        fi
        if [ "$idx" != "$((i + 1))" ] || [ "$out" != "$primary" ]; then
            niri msg action move-workspace-to-index --reference "$name" "$((i + 1))"
        fi
    done
}

sync
# Re-sync when this script is edited (polled; no inotify dependency).
(
    last=$(stat -c %Y "$SELF" 2>/dev/null)
    while sleep 2; do
        cur=$(stat -c %Y "$SELF" 2>/dev/null)
        [ "$cur" != "$last" ] && { last=$cur; sync; }
    done
) &
# Outputs connecting/disconnecting shuffle workspaces and emit WorkspacesChanged.
niri msg --json event-stream | while read -r line; do
    case "$line" in
        '{"WorkspacesChanged"'*) sync ;;
    esac
done
