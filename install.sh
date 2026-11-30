#!/usr/bin/env bash
# tutorIA installer for Claude Code (Linux, macOS, Windows through Git Bash).
#   ./install.sh              install or update
#   ./install.sh --uninstall  remove what this script installed
# Works with bash 3.2 (the macOS default), so no bash 4 features.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
dest="$HOME/.claude"
settings="$dest/settings.json"
manifest="$dest/.tutoria-installed"
hook_cmd='bash "$HOME/.claude/hooks/guard-learning-lines.sh"'
hook_matcher='Edit|MultiEdit|Write|Bash|PowerShell'
min_onfailure='2.1.295'   # first Claude Code version with "onFailure"

files="skills/check/SKILL.md
output-styles/tutor.md
output-styles/ship.md
learning-mode.md
hooks/guard-learning-lines.sh"

# Messages in Spanish when the system language is Spanish, English otherwise.
case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in es*) es=1 ;; *) es=0 ;; esac
say() { if [ "$es" = 1 ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi; }
die() { say "Error: $1" "Error: $2" >&2; exit 1; }

sum() { cksum < "$1" | cut -d' ' -f1,2; }

# Prints 1 if version $1 >= version $2 (numeric, dot-separated).
version_ge() {
    local IFS=. i
    local -a a=($1) b=($2)   # split on dots (deliberately unquoted)
    for i in 0 1 2; do
        [ "${a[i]:-0}" -gt "${b[i]:-0}" ] && return 0
        [ "${a[i]:-0}" -lt "${b[i]:-0}" ] && return 1
    done
    return 0
}

# Recorded checksum of a file this script installed earlier, if any.
recorded() { [ -f "$manifest" ] && grep -F "  $1" "$manifest" | head -n1 | cut -d' ' -f1,2 || true; }

# Writes settings.json through jq: $1 is the filter, extra args go to jq.
edit_settings() {
    local filter=$1; shift
    local tmp="$settings.tmp.$$"
    if [ -f "$settings" ]; then
        jq empty "$settings" 2>/dev/null || die "$settings no es JSON válido; arréglalo y vuelve a ejecutar." "$settings is not valid JSON; fix it and run again."
        jq "$@" "$filter" "$settings" > "$tmp"
        if cmp -s "$tmp" "$settings"; then rm -f -- "${tmp:?}"; return; fi
        cp -- "$settings" "$settings.bak"
        say "  copia de seguridad: $settings.bak" "  backup: $settings.bak"
    else
        jq -n "$@" "{} | $filter" > "$tmp"
    fi
    mv -- "$tmp" "$settings"
}

# Removes our hook from every PreToolUse group and drops groups/keys left empty.
remove_hook='
  if (.hooks.PreToolUse | type) == "array" then
    .hooks.PreToolUse |= (map(.hooks = ((.hooks // []) | map(select(.command != $cmd))))
                          | map(select((.hooks | length) > 0)))
    | if (.hooks.PreToolUse | length) == 0 then del(.hooks.PreToolUse) else . end
    | if (.hooks | length) == 0 then del(.hooks) else . end
  else . end'

command -v jq >/dev/null 2>&1 || die \
"falta jq. Instálalo:  Arch: sudo pacman -S jq · Debian/Ubuntu: sudo apt install jq · macOS: brew install jq · Windows: winget install jqlang.jq" \
"jq is missing. Install it:  Arch: sudo pacman -S jq · Debian/Ubuntu: sudo apt install jq · macOS: brew install jq · Windows: winget install jqlang.jq"

if [ "${1:-}" = "--uninstall" ]; then
    say "Desinstalando tutorIA de $dest" "Uninstalling tutorIA from $dest"
    for f in $files; do
        t="$dest/$f"
        [ -f "$t" ] || continue
        if [ "$(sum "$t")" = "$(recorded "$f")" ]; then
            rm -f -- "${t:?}"
            rmdir -- "$(dirname -- "$t")" 2>/dev/null || true
        else
            say "  se queda (lo modificaste): $t" "  kept (you changed it): $t"
        fi
    done
    [ -f "$settings" ] && edit_settings "$remove_hook" --arg cmd "$hook_cmd"
    rm -f -- "${manifest:?}"
    say "Listo. Las líneas @~/.claude/learning-mode.md en tus CLAUDE.md ya no hacen nada; bórralas cuando quieras." \
        "Done. Any @~/.claude/learning-mode.md lines in your CLAUDE.md files now do nothing; delete them when you like."
    exit 0
fi

[ -z "${1:-}" ] || die "opción desconocida: $1 (usa --uninstall o nada)" "unknown option: $1 (use --uninstall or nothing)"

say "Instalando tutorIA en $dest" "Installing tutorIA into $dest"

# onFailure makes a crashed hook block instead of letting the call through,
# but only newer Claude Code understands it.
onfailure=false
if command -v claude >/dev/null 2>&1; then
    v=$(claude --version 2>/dev/null | grep -oE '^[0-9]+\.[0-9]+\.[0-9]+' || true)
    if [ -n "$v" ] && version_ge "$v" "$min_onfailure"; then
        onfailure=true
    else
        say "  Aviso: Claude Code ${v:-?} es anterior a $min_onfailure. Actualízalo y vuelve a ejecutar esto para que el guardián falle de forma segura." \
            "  Warning: Claude Code ${v:-?} is older than $min_onfailure. Update it and run this again so the guard fails safe."
    fi
else
    say "  Aviso: no encuentro el comando claude. Instala Claude Code: https://code.claude.com/docs" \
        "  Warning: the claude command isn't on PATH. Install Claude Code: https://code.claude.com/docs"
    onfailure=true   # assume a current install
fi

mkdir -p -- "$dest"
new_manifest="$manifest.tmp.$$"
: > "$new_manifest"
for f in $files; do
    s="$repo/claude-code/$f"
    t="$dest/$f"
    mkdir -p -- "$(dirname -- "$t")"
    if [ -f "$t" ] && ! cmp -s "$s" "$t" && [ "$(sum "$t")" != "$(recorded "$f")" ]; then
        # Not ours, or changed since we installed it: keep a copy.
        cp -- "$t" "$t.bak"
        say "  copia de seguridad: $t.bak" "  backup: $t.bak"
    fi
    cp -- "$s" "$t"
    printf '%s  %s\n' "$(sum "$t")" "$f" >> "$new_manifest"
done
chmod +x "$dest/hooks/guard-learning-lines.sh"
mv -- "$new_manifest" "$manifest"

# Replace any earlier copy of our hook entry with the current one.
edit_settings "$remove_hook"'
  | .hooks.PreToolUse = ((.hooks.PreToolUse // []) + [{
      matcher: $matcher,
      hooks: [{type: "command", command: $cmd} + (if $onfailure then {onFailure: "block"} else {} end)]
    }])' \
    --arg cmd "$hook_cmd" --arg matcher "$hook_matcher" --argjson onfailure "$onfailure"

say "
Listo. Siguientes pasos:
  - Tutor o Ship: en Claude Code escribe /config y elige el estilo de salida (Output style).
  - /check: escribe /check 0 (veredicto) hasta /check 4 (arreglo) sobre código que escribiste tú.
  - Modo aprendizaje para un curso: añade esta línea al CLAUDE.md de la carpeta del curso:
        @~/.claude/learning-mode.md
    y, si quieres poder pedir que lo haga por ti, otra línea:
        learning-override: allowed
Reinicia Claude Code para que cargue el hook." \
"
Done. Next steps:
  - Tutor or Ship: in Claude Code type /config and pick the Output style.
  - /check: type /check 0 (verdict) up to /check 4 (fix) on code you wrote yourself.
  - Learning mode for a course: add this line to the CLAUDE.md in the course folder:
        @~/.claude/learning-mode.md
    and, if you want to be able to ask for it to just do the work, another line:
        learning-override: allowed
Restart Claude Code so it loads the hook."
