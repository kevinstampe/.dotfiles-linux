# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"
export DOTNET_ROOT=$HOME/.dotnet
export NPM_BIN=$HOME/.npm_packages/bin
export PATH=$PATH:$DOTNET_ROOT:$DOTNET_ROOT/tools:$NPM_BIN
export SSL_CERT_DIR="$HOME/.local/share/test-common-trust:$HOME/.aspnet/dev-certs/trust:/etc/ssl/certs"
export FunctionAppHostPath="$HOME/.npm_packages/lib/node_modules/azure-functions-core-tools/bin/func.dll"
export DotnetExecutablePath="$DOTNET_ROOT/dotnet"

alias yay=paru

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="simplerich"
source ~/.simplerich/simplerich-zsh-theme/zsh-git-prompt/zshrc.sh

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
# DISABLE_MAGIC_FUNCTIONS="true"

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
plugins=(git)

source $HOME/.local/bin/env
source $ZSH/oh-my-zsh.sh

# Start the tmux session if not already in the tmux session and using Ghostty
if [[ "$TERM_PROGRAM" == "ghostty" && ! -n $TMUX  ]]; then
  # Get the session IDs
  session_ids="$(tmux list-sessions)"

  # Create new session if no sessions exist
  if [[ -z "$session_ids" ]]; then
    tmux new-session
  fi

  # Select from following choices
  #   - Attach existing session
  #   - Create new session
  #   - Start without tmux
  create_new_session="Create new session"
  start_without_tmux="Start without tmux"
  choices="$session_ids\n${create_new_session}:\n${start_without_tmux}:"
  choice="$(echo $choices | fzf | cut -d: -f1)"

  if expr "$choice" : "[0-9]*$" >&/dev/null; then
    # Attach existing session
    tmux attach-session -t "$choice"
  elif [[ "$choice" = "${create_new_session}" ]]; then
    # Create new session
    tmux new-session
  elif [[ "$choice" = "${start_without_tmux}" ]]; then
    # Start without tmux
    :
  fi
fi

function update_tmux_title {
  if [[ -n "$TMUX" ]]; then
    local pwd_real="$(realpath "$PWD")"
    local home_real="$(realpath "$HOME")"
    local is_home=0
    local path=""

    if [[ "$pwd_real" == "$home_real" || "$pwd_real" == "$home_real/"* ]]; then
      is_home=1
      path="~${pwd_real#$home_real}"
    else
      path="$pwd_real"
    fi

    # Convert to array split by '/'
    local -a parts
    IFS='/' read -rA parts <<< "$path"

    # Extract first element (~ or empty for /), and rest of path
    local prefix=""
    parts=("${parts[@]:1}")
    local count=${#parts[@]}

    if (( is_home==1 )); then
      prefix="~/"
    else
      prefix="/"
    fi

    local shown=""
    if (( count == 0 )); then
      shown="$prefix"
    elif (( count <= 1 )); then
      shown="$prefix$(IFS=/; echo "${parts[*]}")"
    else
      local last_parts=("${parts[@]: -1}")
      shown="$prefix../$(IFS=/; echo "${last_parts[*]}")"
    fi

    /usr/bin/tmux rename-window "$shown"
  fi
}
precmd_functions+=(update_tmux_title)

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

export EDITOR='nvim'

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

. "$HOME/.local/bin/env"

autoload -Uz compinit
compinit
# End of lines added by compinstall

VBOX_USB=usbfs

# opencode
export PATH=/home/kevinstampe/.opencode/bin:$PATH

# local secrets (not tracked in dotfiles)
[[ -f "$HOME/.config/zsh/secrets.zsh" ]] && source "$HOME/.config/zsh/secrets.zsh"

# shift+enter -> literal newline (CSI 13;2u from extended keys)
_zsh_shift_enter_newline() { LBUFFER+=$'\n' }
zle -N _zsh_shift_enter_newline
bindkey '^[[13;2u' _zsh_shift_enter_newline

# Local secrets (not tracked in dotfiles)
[ -f "$HOME/.secrets.zsh" ] && source "$HOME/.secrets.zsh"

# reset stuck mouse tracking on every prompt: killed tmux/ssh/app sessions can
# leave it enabled, making raw SGR mouse sequences (e.g. 35;10;20M) spill into
# the prompt instead of being consumed
_zsh_reset_mouse_tracking() { printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1015l' }
precmd_functions+=(_zsh_reset_mouse_tracking)
