#!/bin/bash

CONFIG_DIR="$HOME/.config/switch-flow"
CONFIG_FILE="$CONFIG_DIR/config.json"
LOG_FILE="$HOME/Library/Logs/SwitchFlow/handle_display_changed.log"

echo "DEBUG (handle_display_changed): Display configuration changed. Re-applying window rules." >> "$LOG_FILE"

# Get all open windows
yabai -m query --windows | jq -c '.[]' | while read -r window_data; do
  WINDOW_ID=$(echo "$window_data" | jq -r '.id')
  WINDOW_APP=$(echo "$window_data" | jq -r '.app')

  echo "DEBUG (handle_display_changed): Processing window ID: $WINDOW_ID, App: $WINDOW_APP" >> "$LOG_FILE"

  if [[ -n "$WINDOW_APP" ]] && [[ "$WINDOW_APP" != "null" ]]; then
    MATCHING_PLACEMENT_ACTION=$(jq -r \
      --arg app_name "$WINDOW_APP" \
      '.window_focus | map(.[]) | flatten | map(select(.[$app_name] != null and .window_placement != null)) | .[0].window_placement // empty' "$CONFIG_FILE" | head -n 1)

    echo "DEBUG (handle_display_changed): MATCHING_PLACEMENT_ACTION for $WINDOW_APP=$MATCHING_PLACEMENT_ACTION" >> "$LOG_FILE"

    if [[ -n "$MATCHING_PLACEMENT_ACTION" ]] && [[ "$MATCHING_PLACEMENT_ACTION" != "null" ]]; then
      echo "Applying window placement for $WINDOW_APP (ID: $WINDOW_ID) with action: $MATCHING_PLACEMENT_ACTION" >> "$LOG_FILE"
      "$HOME/.local/switch-flow/scripts/move_and_position_windows.sh" "$MATCHING_PLACEMENT_ACTION" "$WINDOW_ID"
    fi
  fi
done
