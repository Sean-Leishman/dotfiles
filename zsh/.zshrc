# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Let GPG/pass prompt for the passphrase in this terminal (pinentry-curses).
export GPG_TTY=$(tty)

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"
#
# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git zsh-autosuggestions zsh-syntax-highlighting history-substring-search)

source $ZSH/oh-my-zsh.sh

source $ZSH/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source $ZSH/custom/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh

# Bind arrow keys for history-substring-search.
# Bind the literal escape sequences (work even when $TERM has no terminfo
# entry, e.g. TERM=alacritty without the alacritty terminfo installed):
#   normal cursor mode -> ^[[A / ^[[B   |   application mode -> ^[OA / ^[OB
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down
# Also use terminfo when it's available (guarded so an empty value can't turn
# this into a bindkey query that prints "...undefined-key" on startup):
[[ -n "$terminfo[kcuu1]" ]] && bindkey "$terminfo[kcuu1]" history-substring-search-up
[[ -n "$terminfo[kcud1]" ]] && bindkey "$terminfo[kcud1]" history-substring-search-down


# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#
# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/seanleishman/anaconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/seanleishman/anaconda3/etc/profile.d/conda.sh" ]; then
# . "/home/seanleishman/anaconda3/etc/profile.d/conda.sh"  # commented out by conda initialize
    else
# export PATH="/home/seanleishman/anaconda3/bin:$PATH"  # commented out by conda initialize
    fi
fi
unset __conda_setup

source ~/.profile
alias icat="kitten icat"

# Wake the big PC. Only the always-on homelab box (tailnet 100.102.95.117) is
# cabled to it, so every other machine runs the script there over SSH.
wake() {
  local script=~/Projects/homelab/scripts/wake-bigpc.sh
  if [[ -x $script ]]; then $script; else ssh leishmas@100.102.95.117 "$script"; fi
}

# oh-my-posh draws its prompt with Nerd Font glyphs, which the LOCAL terminal
# renders -- so it is correct over SSH to any box, however bare that box is.
# The exception is the physical console (TERM=linux): the kernel framebuffer
# font has no Nerd Font glyphs, so every icon renders as a tofu box. Headless
# servers are exactly where you end up on a TTY, so degrade there instead.
if [[ "$TERM" == "linux" || "$TERM" == "dumb" ]]; then
  PROMPT='%F{green}%n@%m%f:%F{blue}%~%f%# '
elif command -v oh-my-posh >/dev/null 2>&1; then
  eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/stelbent.minimal.time.json)"
else
  # oh-my-posh not installed (e.g. `stow`-only setup on a server, no install.sh)
  PROMPT='%F{green}%n@%m%f:%F{blue}%~%f%# '
fi
eval "$(zoxide init zsh)"

POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(anaconda ...ENVS)

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
eval "$(uv generate-shell-completion zsh)"

# fzf keybindings + completion: Ctrl-R (history), Ctrl-T (files), Alt-C (cd).
# Prefer `fzf --zsh` (fzf >= 0.48); fall back to ~/.fzf.zsh, then to the
# scripts shipped by the Debian/Pop apt package under /usr/share/doc/fzf.
if command -v fzf >/dev/null; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  elif [ -f ~/.fzf.zsh ]; then
    source ~/.fzf.zsh
  else
    [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
    [ -f /usr/share/doc/fzf/examples/completion.zsh ] && source /usr/share/doc/fzf/examples/completion.zsh
  fi
fi

# fd for fzf's file lists: faster than find, skips .gitignore'd files, shows dotfiles.
# Debian/Ubuntu ship the binary as fdfind.
_fd=$(whence -p fd || whence -p fdfind)
if [[ -n $_fd ]]; then
  [[ $_fd == *fdfind ]] && alias fd=fdfind
  export FZF_DEFAULT_COMMAND="$_fd --type f --hidden --follow --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fd --type d --hidden --follow --exclude .git"
fi
unset _fd

# eza as ls (Omarchy's defaults): long listing, dirs first, icons when a terminal is attached.
if command -v eza >/dev/null; then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

# --- Modern CLI tools (all guarded; a missing tool is just skipped) ---

# bat: colourised cat + pager for man pages and fzf previews.
if command -v bat >/dev/null; then
  alias cat='bat --paging=never'
  # ansi: bat uses the terminal's own palette, so it follows the alacritty theme.
  export BAT_THEME=ansi
  # ff: fuzzy-find a file with a preview; prints the chosen path.
  alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
  # show file contents in fzf Ctrl-T preview
  export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {} 2>/dev/null || ls -la {}'"
fi

# Handy aliases for the new tools (only set when installed).
command -v lazygit >/dev/null && alias lg='lazygit'
command -v btop    >/dev/null && alias top='btop'
command -v dust    >/dev/null && alias du='dust'
command -v duf     >/dev/null && alias df='duf'
command -v procs   >/dev/null && alias pps='procs'

# fkill: fuzzy-pick one or more processes with fzf and kill them.
# Usage: fkill [signal]   (defaults to SIGKILL/9)
fkill() {
  local pids
  pids=$(ps -ef | sed 1d | fzf -m --header='[fkill: TAB to multi-select]' | awk '{print $2}')
  [ -n "$pids" ] && echo "$pids" | xargs -r kill "-${1:-9}"
}

# yazi: `y` opens the file manager and cd's to the last dir on quit.
if command -v yazi >/dev/null; then
  y() {
    local tmp; tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    yazi "$@" --cwd-file="$tmp"
    local cwd; cwd="$(command cat -- "$tmp")"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# atuin: SQLite-backed shell history; owns Ctrl-R (sourced after fzf so it
# wins that binding). --disable-up-arrow keeps Up/Down on history-substring-search.
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# kimi-code
export PATH="$HOME/.kimi-code/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"
