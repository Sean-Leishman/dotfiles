#!/usr/bin/env bash
#
# One-shot dotfiles bootstrap.
#   - installs system packages for your distro (packages/<distro>.txt)
#   - installs oh-my-zsh + zsh plugins + oh-my-posh (idempotent)
#   - installs patched Nerd Fonts (Iosevka, FiraCode, …) + refreshes the font cache
#   - symlinks every package into $HOME with GNU Stow, backing up any
#     pre-existing real files first (so it never hard-fails on a fresh box)
#
# Safe to re-run. Usage:  ./install.sh, or ./install.sh --help to choose parts
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR"

# Everything below belongs to a part, and each part can be chosen or left out.
usage() {
  cat <<'EOF'
Usage: ./install.sh [--server] [--only a,b] [--skip a,b] [--with a,b]

  (no option)   every part except tmux-boot
  --server      headless: leaves out fonts, desktop and rust, and installs a short package list
  --only a,b    just these parts
  --skip a,b    leave these out
  --with a,b    add these

Parts:
  packages      system packages from packages/<distro>.txt (sudo)
  fonts         Nerd Fonts
  shell         zsh, bash, git, jj and prompt config; Oh My Zsh, oh-my-posh, uv
  nvim          Neovim config
  tmux          tmux keys, look and project picker; scripts in bin/
  tmux-agents   agent sidebar, picker, board and review keys; adds tmux
  tmux-restore  save windows and agents, and bring them back when tmux starts; adds tmux
  tmux-boot     start tmux at boot; adds tmux-restore
  agents        Claude, Codex, OpenCode and tuicr config, Claude plugins, scripts in bin/
  desktop       Hyprland and its apps' config, Flatpak apps, wallpapers
  rust          Rust tools from packages/cargo.txt
  tailscale     Tailscale (sudo)

Env: STOW_FOLDERS=a,b,c   link exactly these folders, whatever the parts
EOF
}

SERVER=0
PARTS=(packages fonts shell nvim tmux tmux-agents tmux-restore agents desktop rust tailscale)
SKIP=() WITH=()
while [ $# -gt 0 ]; do
  case "$1" in
    --server) SERVER=1; SKIP+=(fonts desktop rust) ;;
    --only|--skip|--with)
      [ -n "${2:-}" ] || { echo "$1 needs a list of parts (try --help)" >&2; exit 2; }
      IFS=',' read -r -a names <<< "$2"
      for name in "${names[@]}"; do
        grep -q "^  $name  " <<< "$(usage)" || { echo "unknown part: $name (try --help)" >&2; exit 2; }
      done
      case "$1" in
        --only) PARTS=("${names[@]}") ;;
        --skip) SKIP+=("${names[@]}")
          if [[ " ${names[*]} " == *" tmux "* ]]; then SKIP+=(tmux-agents tmux-restore); fi ;;
        --with) WITH+=("${names[@]}") ;;
      esac
      shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

want() { [[ " ${WITH[*]} " == *" $1 "* || " ${PARTS[*]} " == *" $1 "* && " ${SKIP[*]} " != *" $1 "* ]]; }
if want tmux-boot; then WITH+=(tmux-restore); fi
if want tmux-agents || want tmux-restore; then WITH+=(tmux); fi

# Stow packages (each dir mirrors $HOME) that the chosen parts need. Order doesn't matter.
if [ -n "${STOW_FOLDERS:-}" ]; then
  IFS=',' read -r -a STOWED_FOLDERS <<< "$STOW_FOLDERS"
else
  STOWED_FOLDERS=()
  if want shell; then STOWED_FOLDERS+=(bash profile zsh git jj oh-my-posh gdb); fi
  if want nvim; then STOWED_FOLDERS+=(nvim); fi
  for part in tmux tmux-agents tmux-restore; do
    if want "$part"; then STOWED_FOLDERS+=("$part"); fi
  done
  if want agents; then STOWED_FOLDERS+=(opencode tuicr claude agents codex); fi
  if want desktop; then STOWED_FOLDERS+=(hypr waybar alacritty rofi walker waypaper kanata); fi
  if want tmux || want agents || want desktop; then STOWED_FOLDERS+=(bin); fi
fi

# The subset of packages/<distro>.txt worth having with no display attached.
SERVER_PKGS=(stow git curl zsh tmux neovim tree-sitter-cli zoxide fzf ripgrep fd-find btop)

log()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# 1. System packages
# ---------------------------------------------------------------------------
distro_id() { if [ -r /etc/os-release ]; then . /etc/os-release && echo "${ID:-unknown}"; else echo unknown; fi; }

# strip blank lines, full-line comments, and inline "  # ..." comments
pkglist() { sed -e 's/[[:space:]]*#.*$//' -e '/^[[:space:]]*$/d' "$1"; }

install_packages() {
  local id; id="$(distro_id)"
  case "$id" in
    fedora)
      command -v dnf >/dev/null || die "dnf not found on a Fedora system?"
      if [ "$SERVER" -eq 1 ]; then
        log "Installing server package subset via dnf (${#SERVER_PKGS[@]} packages)"
        sudo dnf install -y "${SERVER_PKGS[@]}"
        return
      fi
      log "Installing packages via dnf (packages/fedora.txt)"
      # shellcheck disable=SC2046
      sudo dnf install -y $(pkglist packages/fedora.txt)
      # walker (primary launcher) isn't in Fedora repos — pull it from Copr.
      if ! command -v walker >/dev/null; then
        log "Enabling Copr errornointernet/walker and installing walker"
        sudo dnf copr enable -y errornointernet/walker && sudo dnf install -y walker \
          || warn "walker install failed; Super+R falls back to wofi until walker is installed."
      fi
      ;;
    debian|ubuntu|pop|linuxmint|neon)
      command -v apt-get >/dev/null || die "apt-get not found on a Debian-like system?"
      if [ "$SERVER" -eq 1 ]; then
        log "Installing server package subset via apt (${#SERVER_PKGS[@]} packages)"
        sudo apt-get update
        sudo apt-get install -y "${SERVER_PKGS[@]}"
        return
      fi
      log "Installing packages via apt (packages/debian.txt)"
      sudo apt-get update
      # shellcheck disable=SC2046
      sudo apt-get install -y $(pkglist packages/debian.txt) \
        || warn "Some apt packages failed — likely the Hyprland ecosystem on an older release. See packages/debian.txt notes."
      ;;
    *)
      warn "Unsupported distro id='$id'. Skipping package install."
      warn "Add packages/$id.txt and a case in install_packages() to support it."
      ;;
  esac
}

# ---------------------------------------------------------------------------
# 2. Shell extras (idempotent)
# ---------------------------------------------------------------------------
install_oh_my_zsh() {
  local omz="${ZSH:-$HOME/.oh-my-zsh}"
  # Gate on the framework entrypoint, NOT just the directory: the plugin loop
  # below creates ~/.oh-my-zsh/custom/plugins/..., so the dir can exist while the
  # framework itself is missing. A plain `-d` check skipped the framework install
  # on every re-run, leaving .zshrc unable to source oh-my-zsh.sh.
  if [ ! -f "$omz/oh-my-zsh.sh" ]; then
    log "Installing Oh My Zsh framework"
    # The official installer aborts when ~/.oh-my-zsh exists, so clone the repo
    # to a temp dir and copy everything EXCEPT custom/ into place — that way any
    # already-cloned plugins under custom/ survive.
    local tmp; tmp="$(mktemp -d)"
    if git clone --depth 1 -q https://github.com/ohmyzsh/ohmyzsh.git "$tmp/omz"; then
      mkdir -p "$omz"
      ( cd "$tmp/omz" && for f in $(ls -A | grep -v '^custom$'); do cp -a "$f" "$omz/"; done )
    else
      warn "Oh My Zsh clone failed; the shell will warn until it's installed."
    fi
    rm -rf "$tmp"
  else
    log "Oh My Zsh already present"
  fi

  local custom="${ZSH_CUSTOM:-$omz/custom}"
  local -A plugins=(
    [zsh-syntax-highlighting]="https://github.com/zsh-users/zsh-syntax-highlighting.git"
    [zsh-history-substring-search]="https://github.com/zsh-users/zsh-history-substring-search"
    [zsh-autosuggestions]="https://github.com/zsh-users/zsh-autosuggestions"
  )
  for name in "${!plugins[@]}"; do
    if [ ! -d "$custom/plugins/$name" ]; then
      log "Cloning zsh plugin: $name"
      git clone --depth 1 "${plugins[$name]}" "$custom/plugins/$name"
    fi
  done
}

install_oh_my_posh() {
  if command -v oh-my-posh >/dev/null; then log "oh-my-posh already present"; return; fi
  log "Installing oh-my-posh -> ~/.local/bin"
  mkdir -p "$HOME/.local/bin"
  curl -s https://ohmyposh.dev/install.sh | bash -s -- -d "$HOME/.local/bin" \
    || warn "oh-my-posh install failed; the shell prompt will warn until it's installed."
}

# uv (Astral's Python package/project manager). Installs to ~/.local/bin, which
# the rc files already put on PATH. .zshrc runs `uv generate-shell-completion zsh`
# at startup, so a missing uv makes every new shell print "command not found".
install_uv() {
  if command -v uv >/dev/null 2>&1 || [ -x "$HOME/.local/bin/uv" ]; then
    log "uv already present"; return
  fi
  log "Installing uv -> ~/.local/bin"
  curl -LsSf https://astral.sh/uv/install.sh | sh \
    || warn "uv install failed; new shells will warn until uv is installed."
}

# Nerd Fonts (patched programming fonts with powerline/icon glyphs). The distro
# packages ship the *unpatched* builds (see packages/*.txt), so waybar/rofi/alacritty
# icons break on them — we pull the patched releases straight from ryanoasis/nerd-fonts
# into ~/.local/share/fonts. Idempotent: skips any font whose dir already exists.
# Override the set with NERD_FONTS="Iosevka,FiraCode", or skip with SKIP_NERD_FONTS=1.
NERD_FONTS_VERSION="v3.4.0"
install_nerd_fonts() {
  [ -n "${SKIP_NERD_FONTS:-}" ] && { log "Skipping Nerd Fonts (SKIP_NERD_FONTS set)"; return 0; }
  command -v curl >/dev/null || { warn "curl missing; skipping Nerd Fonts"; return 0; }
  command -v unzip >/dev/null || { warn "unzip missing; skipping Nerd Fonts"; return 0; }

  local fonts
  if [ -n "${NERD_FONTS:-}" ]; then
    IFS=',' read -r -a fonts <<< "$NERD_FONTS"
  else
    fonts=(Iosevka FiraCode JetBrainsMono CascadiaCode)
  fi

  local dest="$HOME/.local/share/fonts/nerd-fonts"
  local base="https://github.com/ryanoasis/nerd-fonts/releases/download/$NERD_FONTS_VERSION"
  mkdir -p "$dest"
  local installed_any=""
  for f in "${fonts[@]}"; do
    if [ -d "$dest/$f" ] && [ -n "$(find "$dest/$f" -name '*.ttf' -o -name '*.otf' 2>/dev/null | head -1)" ]; then
      log "Nerd Font already present: $f"
      continue
    fi
    log "Installing Nerd Font: $f ($NERD_FONTS_VERSION)"
    local tmp; tmp="$(mktemp -d)"
    if curl -fL --retry 3 --connect-timeout 30 -o "$tmp/$f.zip" "$base/$f.zip"; then
      mkdir -p "$dest/$f"
      unzip -oq "$tmp/$f.zip" -d "$dest/$f" -x "*.md" "*.txt" "*Windows Compatible*" \
        || unzip -oq "$tmp/$f.zip" -d "$dest/$f"
      installed_any=1
    else
      warn "Nerd Font $f download failed (check network); skipping."
    fi
    rm -rf "$tmp"
  done
  [ -n "$installed_any" ] && refresh_fonts || true
}

refresh_fonts() {
  if command -v fc-cache >/dev/null; then log "Refreshing font cache"; fc-cache -f >/dev/null; fi
}

# Flatpak GUI apps (Flathub) from packages/flatpak.txt — zen, spotify, obsidian.
install_flatpaks() {
  [ -f packages/flatpak.txt ] || return 0
  command -v flatpak >/dev/null || { warn "flatpak missing; skipping flatpak apps"; return 0; }
  log "Installing Flatpak apps (Flathub)"
  flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  # shellcheck disable=SC2046
  flatpak install -y flathub $(pkglist packages/flatpak.txt) || warn "some flatpak apps failed to install"
}

# Cargo TUIs (packages/cargo.txt) — e.g. spotify_player. Bootstraps rustup if needed.
install_cargo_crates() {
  [ -f packages/cargo.txt ] || return 0
  [ -s "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
  if ! command -v cargo >/dev/null && command -v rustup-init >/dev/null; then
    log "Initializing Rust toolchain (rustup)"
    rustup-init -y >/dev/null 2>&1 && . "$HOME/.cargo/env"
  fi
  command -v cargo >/dev/null || { warn "cargo unavailable; skipping cargo crates (install 'rustup' + run rustup-init)"; return 0; }
  while IFS= read -r crate; do
    # Already installed from the distro (Fedora packages most of these under the crate's name).
    if command -v rpm >/dev/null && rpm -q "$crate" >/dev/null 2>&1; then
      log "$crate already installed by dnf; skipping cargo build"; continue
    fi
    log "cargo install $crate"
    # yazi-build only installs with --force (it ships `yazi`/`ya`, not a `yazi-build` binary)
    if [ "$crate" = yazi-build ]; then
      cargo install --force yazi-build || warn "cargo install yazi-build failed (check build deps)"
    else
      cargo install "$crate" || warn "cargo install $crate failed (check build deps)"
    fi
  done < <(pkglist packages/cargo.txt)
}

# Tailscale (WireGuard mesh VPN). Uses the official installer, which adds the
# correct repo and installs the package for every supported distro (Fedora,
# Debian/Ubuntu, etc.), so we don't have to track repo URLs per-distro.
# Enables the daemon but does NOT run `tailscale up` — that needs interactive
# auth (a browser login). Set SKIP_TAILSCALE=1 to skip this step entirely.
install_tailscale() {
  [ -n "${SKIP_TAILSCALE:-}" ] && { log "Skipping Tailscale (SKIP_TAILSCALE set)"; return 0; }
  if command -v tailscale >/dev/null 2>&1; then
    log "tailscale already installed"
  else
    log "Installing Tailscale (official installer)"
    curl -fsSL https://tailscale.com/install.sh | sh \
      || { warn "tailscale install failed; skipping (see https://tailscale.com/download)"; return 0; }
  fi
  # Enable + start the daemon (idempotent; harmless if the installer already did).
  if command -v systemctl >/dev/null 2>&1; then
    sudo systemctl enable --now tailscaled >/dev/null 2>&1 \
      || warn "could not enable tailscaled service (enable it manually)"
  fi
  # Hint if not yet connected to a tailnet.
  tailscale status >/dev/null 2>&1 \
    || warn "Tailscale installed but not connected — run:  sudo tailscale up"
}

# Bootstrap TPM (tmux plugin manager) + install the plugins from ~/.tmux.conf.
# Plugins live at ~/.tmux/plugins (TPM's default) and are NOT tracked in the repo.
# Run AFTER stow so ~/.tmux.conf exists for install_plugins to read.
install_tmux_plugins() {
  command -v tmux >/dev/null || return 0
  local tpm="$HOME/.tmux/plugins/tpm"
  if [ ! -d "$tpm" ]; then
    log "Bootstrapping TPM (tmux plugin manager)"
    git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
  fi
  if [ -x "$tpm/bin/install_plugins" ]; then
    log "Installing tmux plugins via TPM"
    "$tpm/bin/install_plugins" || warn "TPM install_plugins failed; open tmux and press <prefix> + I"
  fi
}

enable_tmux_boot() {
  command -v systemctl >/dev/null || { warn "no systemd; tmux won't start at boot"; return 0; }
  log "Starting tmux at boot"
  systemctl --user enable --now "$DOTFILES_DIR/systemd/tmux-boot.service" \
    || { warn "could not enable systemd/tmux-boot.service"; return 0; }
  [ "$(loginctl show-user "$USER" -p Linger --value 2>/dev/null)" = yes ] \
    || warn "tmux will start when you log in. Unless this machine logs in by itself, run: loginctl enable-linger"
}

# Claude Code mods kept in this repo (claude-plugins/, listed in .claude-plugin/marketplace.json at
# the repo root, which is the folder the marketplace is added from). Installed in place, so an
# edit here reaches a session with /reload-plugins, no reinstall.
install_claude_plugins() {
  command -v claude >/dev/null || return 0
  log "Installing Claude Code mods from claude-plugins/"
  claude plugin marketplace add "$DOTFILES_DIR" \
    && claude plugin install tuicr@dotfiles --scope user \
    && claude plugin install diff-budget@dotfiles --scope user \
    || warn "Claude Code mod install failed; run: claude plugin marketplace add $DOTFILES_DIR && claude plugin install tuicr@dotfiles && claude plugin install diff-budget@dotfiles"
}

# Claude Code's fullscreen renderer on every host. Unset, Claude Code picks the renderer per
# setup, so one box gets fullscreen and another classic. Merged into the existing settings.json
# rather than stowed: Claude Code rewrites that file itself (permissions, /tui, /config), which
# would replace a stowed symlink with a plain copy.
configure_claude_settings() {
  command -v claude >/dev/null || return 0
  command -v jq >/dev/null || { warn "jq not found; set \"tui\": \"fullscreen\" in ~/.claude/settings.json by hand"; return 0; }
  local f="$HOME/.claude/settings.json" tmp
  mkdir -p "$HOME/.claude"
  [ -s "$f" ] || echo '{}' >"$f"
  tmp=$(mktemp)
  # attribution: the no-AI-attribution rule as a setting, not prose. The guard hook is added once.
  if jq '.tui = "fullscreen"
      | .attribution = {"commit": "", "pr": ""}
      | .hooks.PreToolUse = ((.hooks.PreToolUse // [])
          | if any(.[]; any(.hooks[]?; .command | test("agent-guard"))) then .
            else . + [{"matcher": "Bash", "hooks": [{"type": "command", "command": "$HOME/.local/scripts/agent-guard", "timeout": 5}]}] end)' \
      "$f" >"$tmp"; then
    mv "$tmp" "$f"
    log "Claude Code: tui = fullscreen, attribution off, agent-guard hook"
  else
    rm -f "$tmp"
    warn "~/.claude/settings.json is not valid JSON; left it alone (set \"tui\": \"fullscreen\" by hand)"
  fi
  # Codex reads ~/.codex/AGENTS.md, not ~/.claude/CLAUDE.md: point it at the same global rules.
  if [ -d "$HOME/.codex" ]; then
    ln -sfn "$DOTFILES_DIR/claude/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md"
  fi
}

# Pull in submodules (the nvim config lives in its own repo). Harmless if the
# repo was cloned with --recursive already, or if there are no submodules.
init_submodules() {
  [ -f .gitmodules ] || return 0
  command -v git >/dev/null || { warn "git not found; cannot init submodules"; return 0; }
  log "Initializing git submodules (nvim config)"
  # The nvim submodule uses an SSH remote, so this fails on a fresh box with no key
  # loaded. Warn instead of dying (set -e) — the rest of the bootstrap still works.
  git submodule update --init --recursive \
    || warn "submodule init failed (SSH key not set up?); nvim will have no config until: git submodule update --init"
}

# ---------------------------------------------------------------------------
# 3. Stow (back up conflicting real files first)
# ---------------------------------------------------------------------------
backup_and_stow() {
  command -v stow >/dev/null || die "GNU Stow is not installed (expected from the package step)."
  local ts backup; ts="$(date +%Y%m%d-%H%M%S)"; backup="$HOME/.dotfiles-backup-$ts"

  for pkg in "${STOWED_FOLDERS[@]}"; do
    [ -d "$pkg" ] || { warn "package '$pkg' not found, skipping"; continue; }

    # Move any pre-existing, NON-symlink target out of the way so stow won't abort.
    while IFS= read -r rel; do
      local dest="$HOME/$rel"
      [ -e "$dest" ] && [ ! -L "$dest" ] || continue
      # -L only tests the LAST component. On a re-run a PARENT dir is often already a
      # stow symlink into this repo (tree folding), so $dest resolves back to the very
      # file we're about to "back up" — and mv would rip it out of the repo. That is
      # what emptied the nvim submodule working tree. Only back up files that really
      # live outside $DOTFILES_DIR.
      case "$(readlink -f "$dest")" in "$DOTFILES_DIR"/*) continue ;; esac
      mkdir -p "$backup/$(dirname "$rel")"
      mv "$dest" "$backup/$rel"
      log "Backed up $dest"
    done < <(find "$pkg" -type f -printf '%P\n')

    log "Stowing $pkg"
    stow -R -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
  done

  # Trailing `[ -d ] && log` would return 1 when nothing needed backing up, and set -e
  # would abort the rest of the bootstrap. Keep the `|| true`.
  [ -d "$backup" ] && log "Pre-existing files were saved under: $backup" || true
}

# ---------------------------------------------------------------------------
main() {
  log "Dotfiles bootstrap starting (distro: $(distro_id)$([ "$SERVER" -eq 1 ] && echo ", server mode"))"
  if want packages; then install_packages; fi
  if want fonts; then install_nerd_fonts; refresh_fonts; fi
  if want nvim; then init_submodules; fi
  if want shell; then install_oh_my_zsh; install_oh_my_posh; install_uv; fi
  backup_and_stow
  if want tmux; then install_tmux_plugins; fi
  if want tmux-boot; then enable_tmux_boot; fi
  if want agents; then install_claude_plugins; configure_claude_settings; fi
  if want desktop; then install_flatpaks; fi
  if want rust; then install_cargo_crates; fi
  if want tailscale; then install_tailscale; fi
  if want desktop && [ -x bin/.local/scripts/fetch-wallpapers ]; then
    log "Fetching wallpapers -> ~/Pictures/wallpapers"
    bin/.local/scripts/fetch-wallpapers || warn "wallpaper fetch failed (non-fatal)"
  fi
  log "Done."
  if want shell || want tailscale || want desktop; then printf '\nNext steps:\n'; fi
  if want shell; then echo "  - Set zsh as your login shell:   chsh -s \"\$(command -v zsh)\""; fi
  if want tailscale; then echo "  - Connect Tailscale (one-time):   sudo tailscale up"; fi
  if want desktop; then
    echo "  - Log out, then pick the 'Hyprland' session at your display manager"
    echo "    (or from a TTY run:  Hyprland  — uses the no-nest wrapper in ~/.bash_profile)."
  fi
}
main "$@"
