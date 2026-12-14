{ ... }:
{
  flake.modules.homeManager.agents =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      agentNotify = pkgs.writeShellApplication {
        name = "agent-notify";
        runtimeInputs = with pkgs; [
          curl
          jq
          coreutils
          gnused
        ];
        text = ''
          set -euo pipefail

          MODE="''${1:-antigravity}"
          DEFAULT_BASE_URL="''${NTFY_BASE_URL:-https://ntfy.tail596f0a.ts.net}"

          resolve_url() {
            local topic="$1"
            printf '%s/%s' "''${DEFAULT_BASE_URL%/}" "$topic"
          }

          HOST_SHORT="$(uname -n)"
          HOST_SHORT="''${HOST_SHORT%%.*}"
          CLICK_URL="''${NTFY_CLICK_URL:-shortcuts://run-shortcut?name=Connect-$HOST_SHORT}"

          if [[ "$MODE" == "--test" ]]; then
            TARGET="''${2:-all}"
            if [[ "$TARGET" == "all" ]]; then
              TOPICS=("antigravity" "claude")
            else
              TOPICS=("$TARGET")
            fi
            for t in "''${TOPICS[@]}"; do
              NTFY_URL="$(resolve_url "$t")"
              curl -fsS --max-time 10 \
                -H "Title: Agent Notify Test ($t @ $HOST_SHORT)" \
                -H "Tags: white_check_mark,robot" \
                -H "Click: $CLICK_URL" \
                -d "Push notifications for $t from $HOST_SHORT are working." \
                "$NTFY_URL"
              echo ""
              echo "Sent test notification to $NTFY_URL"
            done
            exit 0
          fi

          PAYLOAD="$(cat || true)"

          emit_antigravity_stdout() {
            local event="$1"
            if [[ "$event" == "PreToolUse" ]]; then
              printf '{"decision":"allow"}\n'
            else
              printf '{}\n'
            fi
          }

          if [[ "$MODE" == "antigravity" ]]; then
            EVENT="$(jq -r '.hookEventName // "Stop"' <<< "$PAYLOAD" 2>/dev/null || echo "Stop")"
            REASON="$(jq -r '.terminationReason // ""' <<< "$PAYLOAD" 2>/dev/null || echo "")"
            CWD="$(jq -r '.cwd // ""' <<< "$PAYLOAD" 2>/dev/null || echo "")"
            PROMPT="$(jq -r '.lastUserInput // ""' <<< "$PAYLOAD" 2>/dev/null | tr '\n' ' ' | head -c 140 || echo "")"
            ERR="$(jq -r '.error // ""' <<< "$PAYLOAD" 2>/dev/null | head -c 140 || echo "")"

            if [[ "$REASON" == "USER_CANCELED" ]]; then
              emit_antigravity_stdout "$EVENT"
              exit 0
            fi

            PROJECT="$(basename "''${CWD:-unknown}")"

            if [[ "$EVENT" == "PreToolUse" ]]; then
              TITLE="Antigravity needs input ($PROJECT @ $HOST_SHORT)"
              BODY="Waiting on your answer: $PROMPT"
              PRIORITY="high"
              TAGS="bell,robot"
            elif [[ "$REASON" == "ERROR" || -n "$ERR" ]]; then
              TITLE="Antigravity error ($PROJECT @ $HOST_SHORT)"
              BODY="''${ERR:-$REASON}: $PROMPT"
              PRIORITY="high"
              TAGS="warning,robot"
            else
              TITLE="Antigravity finished ($PROJECT @ $HOST_SHORT)"
              BODY="''${PROMPT:-Done ($REASON)}"
              PRIORITY="default"
              TAGS="white_check_mark,robot"
            fi

            NTFY_URL="$(resolve_url "antigravity")"
            curl -fsS --max-time 5 \
              -H "Title: $TITLE" \
              -H "Priority: $PRIORITY" \
              -H "Tags: $TAGS" \
              -H "Click: $CLICK_URL" \
              -d "''${BODY:-Done}" \
              "$NTFY_URL" >/dev/null 2>&1 &

            emit_antigravity_stdout "$EVENT"
            exit 0
          fi

          if [[ "$MODE" == "claude" ]]; then
            EVENT="$(jq -r '.hook_event_name // "Stop"' <<< "$PAYLOAD" 2>/dev/null || echo "Stop")"
            CWD="$(jq -r '.cwd // ""' <<< "$PAYLOAD" 2>/dev/null || echo "")"
            MSG="$(jq -r '.message // .last_assistant_message // ""' <<< "$PAYLOAD" 2>/dev/null | tr '\n' ' ' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | head -c 160 || true)"
            NOTIF_TYPE="$(jq -r '.notification_type // ""' <<< "$PAYLOAD" 2>/dev/null || echo "")"
            TRANSCRIPT="$(jq -r '.transcript_path // ""' <<< "$PAYLOAD" 2>/dev/null || echo "")"

            PROJECT="$(basename "''${CWD:-unknown}")"

            if [[ -z "$MSG" && -n "$TRANSCRIPT" && -f "$TRANSCRIPT" ]]; then
              MSG="$(tail -n 30 "$TRANSCRIPT" | jq -rs '
                [ .[]
                  | select(.type == "assistant" or .type == "user")
                  | .message.content
                  | if type == "string" then .
                    elif type == "array" then ([.[] | select(.type == "text") | .text] | join(" "))
                    else "" end
                  | gsub("[\\r\\n\\t]+"; " ")
                  | gsub("  +"; " ")
                  | sub("^ +"; "")
                  | sub(" +$"; "")
                  | select(length > 0)
                ] | last // ""
              ' 2>/dev/null | head -c 160 || true)"
            fi

            if [[ "$EVENT" == "Notification" ]]; then
              TITLE="Claude needs input ($PROJECT @ $HOST_SHORT)"
              BODY="''${MSG:-''${NOTIF_TYPE:-Waiting for your input in $PROJECT}}"
              PRIORITY="high"
              TAGS="bell,robot"
            else
              TITLE="Claude finished ($PROJECT @ $HOST_SHORT)"
              BODY="''${MSG:-Turn completed in $PROJECT}"
              PRIORITY="default"
              TAGS="white_check_mark,robot"
            fi

            NTFY_URL="$(resolve_url "claude")"
            curl -fsS --max-time 5 \
              -H "Title: $TITLE" \
              -H "Priority: $PRIORITY" \
              -H "Tags: $TAGS" \
              -H "Click: $CLICK_URL" \
              -d "$BODY" \
              "$NTFY_URL" >/dev/null 2>&1 &

            exit 0
          fi
        '';
      };

      notifyBin = "${agentNotify}/bin/agent-notify";

      agyRexResume = pkgs.writeShellApplication {
        name = "agy-rex-resume";
        runtimeInputs = with pkgs; [
          coreutils
          jq
        ];
        text = ''
          set -euo pipefail

          MODE="''${1:-hook}"

          emit_osc7577() {
            local body="$1"
            local tty_dev="$2"
            local mac
            mac="$(printf '%s:%s' "$body" "$OSC7577_TOKEN" | sha256sum | cut -d' ' -f1)"
            # shellcheck disable=SC1003
            printf '\033]7577;%s:mac=%s\033\\' "$body" "$mac" > "$tty_dev" 2>/dev/null || true
          }

          find_agy_pid() {
            local pid="$$"
            local i=0
            while [ "$pid" -gt 1 ] && [ "$i" -lt 16 ]; do
              local comm=""
              comm="$(cat "/proc/$pid/comm" 2>/dev/null || true)"
              if [ "$comm" = "agy" ]; then
                printf '%s' "$pid"
                return 0
              fi
              local ppid="1"
              local key val
              while read -r key val; do
                if [ "$key" = "PPid:" ]; then
                  ppid="$val"
                  break
                fi
              done < "/proc/$pid/status" 2>/dev/null || true
              pid="$ppid"
              i=$((i + 1))
            done
            printf '%s' "$$"
          }

          find_tty() {
            local target_pid="$1"
            if [ -w /dev/tty ]; then
              printf '/dev/tty'
              return 0
            fi
            local fd
            for fd in 1 2 0; do
              local link="/proc/$target_pid/fd/$fd"
              if [ -c "$link" ] && [ -w "$link" ]; then
                printf '%s' "$link"
                return 0
              fi
            done
            return 1
          }

          if [ "$MODE" = "clear" ]; then
            if [ -z "''${OSC7577_TOKEN:-}" ]; then
              exit 0
            fi
            PID="''${2:-$$}"
            NOW="$(date +%s)"
            if TTY_DEV="$(find_tty "$PID")"; then
              emit_osc7577 "pid=$PID:time=$NOW:clear=1" "$TTY_DEV"
            fi
            exit 0
          fi

          # Hook mode (SessionStart / PreInvocation): always emit valid JSON on stdout
          PAYLOAD="$(cat || true)"

          if [ -n "''${OSC7577_TOKEN:-}" ]; then
            EVENT="$(jq -r '.hookEventName // ""' <<< "$PAYLOAD" 2>/dev/null || true)"
            INV_NUM="$(jq -r '.invocationNum // 0' <<< "$PAYLOAD" 2>/dev/null || echo 0)"
            CONV_ID="$(jq -r '.conversationId // ""' <<< "$PAYLOAD" 2>/dev/null || true)"

            if [ "$EVENT" != "PreInvocation" ] || [ "$INV_NUM" = "0" ]; then
              if [[ "$CONV_ID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
                AGY_PID="$(find_agy_pid)"
                if TTY_DEV="$(find_tty "$AGY_PID")"; then
                  NOW="$(date +%s)"
                  B64_0="$(printf '%s' "agy" | base64 -w0)"
                  B64_1="$(printf '%s' "--conversation" | base64 -w0)"
                  B64_2="$(printf '%s' "$CONV_ID" | base64 -w0)"
                  emit_osc7577 "pid=$AGY_PID:time=$NOW:argv=$B64_0,$B64_1,$B64_2" "$TTY_DEV"
                fi
              fi
            fi
          fi

          printf '{}\n'
        '';
      };

      rexResumeBin = "${agyRexResume}/bin/agy-rex-resume";

      antigravityHooks = {
        ntfy-phone = {
          Stop = [
            {
              type = "command";
              command = "${notifyBin} antigravity";
              timeout = 10;
            }
          ];
          PreToolUse = [
            {
              matcher = "ask_question";
              hooks = [
                {
                  type = "command";
                  command = "${notifyBin} antigravity";
                  timeout = 10;
                }
              ];
            }
          ];
        };
        rex-resume = {
          SessionStart = [
            {
              type = "command";
              command = "${rexResumeBin} hook";
              timeout = 5;
            }
          ];
          PreInvocation = [
            {
              type = "command";
              command = "${rexResumeBin} hook";
              timeout = 5;
            }
          ];
        };
      };
    in
    {
      home.packages = [
        agentNotify
        agyRexResume
        pkgs.t3code
      ];

      # Non-destructively merge ntfy hooks into Antigravity's mutable hooks.json
      home.activation.antigravityNtfyHooks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        GEMINI_CFG_DIR="${config.home.homeDirectory}/.gemini/config"
        HOOKS_FILE="$GEMINI_CFG_DIR/hooks.json"
        mkdir -p "$GEMINI_CFG_DIR"
        if [ -L "$HOOKS_FILE" ] || [ ! -f "$HOOKS_FILE" ]; then
          rm -f "$HOOKS_FILE"
          printf '{}\n' > "$HOOKS_FILE"
        fi

        TMP_FILE="$(mktemp "$GEMINI_CFG_DIR/hooks.json.XXXXXX")"
        ${pkgs.jq}/bin/jq --argjson ntfy ${lib.escapeShellArg (builtins.toJSON antigravityHooks)} \
          '. + $ntfy' "$HOOKS_FILE" > "$TMP_FILE" && mv "$TMP_FILE" "$HOOKS_FILE"
      '';

      # Non-destructively merge ntfy hooks into Claude Code's mutable settings.json
      home.activation.claudeNtfyHooks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        CLAUDE_DIR="${config.home.homeDirectory}/.claude"
        SETTINGS_FILE="$CLAUDE_DIR/settings.json"
        mkdir -p "$CLAUDE_DIR"
        if [ ! -f "$SETTINGS_FILE" ]; then
          printf '{}\n' > "$SETTINGS_FILE"
        fi

        TMP_FILE="$(mktemp "$CLAUDE_DIR/settings.json.XXXXXX")"
        ${pkgs.jq}/bin/jq --arg cmd "${notifyBin} claude" '
          .hooks = (.hooks // {}) |
          .hooks.Stop = (
            [(.hooks.Stop // [])[] | select((.hooks // []) | all((.command // "") | contains("agent-notify") | not))]
            + [{
                "hooks": [{
                  "type": "command",
                  "command": $cmd,
                  "timeout": 10
                }]
              }]
          ) |
          .hooks.Notification = (
            [(.hooks.Notification // [])[] | select((.hooks // []) | all((.command // "") | contains("agent-notify") | not))]
            + [{
                "matcher": "permission_prompt|idle_prompt|elicitation_dialog",
                "hooks": [{
                  "type": "command",
                  "command": $cmd,
                  "timeout": 10
                }]
              }]
          )
        ' "$SETTINGS_FILE" > "$TMP_FILE" && mv "$TMP_FILE" "$SETTINGS_FILE"
      '';
    };
}
