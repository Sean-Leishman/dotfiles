export XDG_CONFIG_HOME=$HOME/.config
# The vault project memory lives in; a work machine sets VAULT earlier (e.g. ~/.zshenv) to its own.
export VAULT="${VAULT:-$HOME/Projects/Nordorn}"

# Preferred editor (git, jj, crontab, etc.); only set when nvim is available.
if command -v nvim >/dev/null 2>&1; then
  export EDITOR=nvim
  export VISUAL=nvim
fi

# User specific environment and startup programs

PATH=$PATH:$HOME/.local/bin:$HOME/bin:$HOME/.local/scripts

export PATH

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"


# >>> coursier install directory >>>
export PATH="$PATH:/home/seanleishman/.local/share/coursier/bin"
# <<< coursier install directory <<<

export PATH=$PATH:~/Packages/zig-linux-x86_64-0.15.0-dev.345+ec2888858

export PATH=$PATH:/usr/local/go/bin
