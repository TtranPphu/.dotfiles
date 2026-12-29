#!/usr/bin/env bash
# Shared battery-module style gate for the status pills (sourced, not executed).
#
# The wide layout shows a percent reading on every battery-family pill
# (laptop battery, headphones, mouse, keyboard halves). When four or more of
# those pills are visible at once, the row is too wide, so they all fall back
# to the compact icon-and-color style instead. The count reads the fetch
# caches directly (no probes, no forks) and matches what each module renders:
# a numeric laptop/mouse percent (zero included), a non-zero headphone
# percent, and both keyboard pills whenever the keyboard has data. right.sh
# resolves the decision once per render and exports
# DOTFILES_BATTERY_SHOW_PERCENT so every pill in the row agrees.
set -u

_battery_mode_self="$(readlink -f "${BASH_SOURCE[0]}")"
_battery_mode_dir="$(dirname -- "$_battery_mode_self")"
# shellcheck source=/dev/null
source "$_battery_mode_dir/fetch-cache.sh"
# shellcheck source=/dev/null
source "$_battery_mode_dir/layout.sh"

# _battery_cache_value <name> <var> -> set <var> to the cached util value,
# returning 1 when the entry is missing or empty. Reads the cache file
# directly so the gate never spawns a probe or refresher.
_battery_cache_value() {
  local file="$FETCH_CACHE_DIR/$1.cache" value
  [ -f "$file" ] || return 1
  _fetch_cache_value "$file" value
  [ -n "$value" ] || return 1
  printf -v "$2" '%s' "$value"
}

# battery_module_count -> set BATTERY_MODULE_COUNT to the number of battery
# pills that will render. Battery and mouse count any numeric percent
# (including 0); headphone excludes missing/zero like headphone.sh does;
# keyboard prints both pills whenever it has data, so it counts two.
battery_module_count() {
  local data cap left count=0

  if _battery_cache_value battery data; then
    cap="${data%% *}"
    if [[ "$cap" =~ ^[0-9]+$ ]]; then
      count=$((count + 1))
    fi
  fi

  if _battery_cache_value headphone data; then
    if [[ "$data" =~ ^[0-9]+$ ]] && [ "$data" -gt 0 ]; then
      count=$((count + 1))
    fi
  fi

  if _battery_cache_value mouse data; then
    cap="${data%% *}"
    if [[ "$cap" =~ ^[0-9]+$ ]]; then
      count=$((count + 1))
    fi
  fi

  if _battery_cache_value keyboard data; then
    left="${data%% *}"
    if [[ -n "$left" ]]; then
      count=$((count + 2))
    fi
  fi

  BATTERY_MODULE_COUNT=$count
}

# battery_show_percent -> exit 0 when the wide percent style still fits: the
# layout is wide and fewer than four battery modules are visible.
battery_show_percent() {
  if [ -n "${DOTFILES_BATTERY_SHOW_PERCENT:-}" ]; then
    [ "$DOTFILES_BATTERY_SHOW_PERCENT" = 1 ]
    return
  fi
  [ "$(layout_size_fast)" = wide ] || return 1
  battery_module_count
  [ "$BATTERY_MODULE_COUNT" -lt 4 ]
}
