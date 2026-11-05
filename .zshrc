###########
### zsh ###
###########

whatami=${(%):-%N}
ts "$whatami starting (sourced by $0)"


# Don't require escaping globbing characters in zsh.
unsetopt nomatch

# Custom $PATH with extra locations.
export PATH=/usr/local/bin:/usr/local/sbin:$HOME/bin:$HOME/.local/bin:$PATH:/opt/homebrew/bin

# Bash-style time output.
export TIMEFMT=$'\nreal\t%*E\nuser\t%*U\nsys\t%*S'

# Alias and function definitions
source ~/.zsh_aliases
source ~/.zsh_functions

# Allow history search via up/down keys https://formulae.brew.sh/formula/zsh-history-substring-search
source $(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh
bindkey "^[[A" history-substring-search-up
bindkey "^[[B" history-substring-search-down

# Completions.
ts Autoload compinit
autoload -Uz compinit

# ts Run compinit
# # This is slow. https://gist.github.com/ctechols/ca1035271ad134841284
# compinit

ts Run compinit_daily
compinit_daily

ts Make completions case insensitive
# Case insensitive.
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'm:{[:lower:][:upper:]}={[:upper:][:lower:]} l:|=* r:|=*' 'm:{[:lower:][:upper:]}={[:upper:][:lower:]} l:|=* r:|=*' 'm:{[:lower:][:upper:]}={[:upper:][:lower:]} l:|=* r:|=*'

ts Add zsh-completions to fpath
fpath=(/usr/local/share/zsh-completions $fpath)

ts Setup highlighting

# Enable https://formulae.brew.sh/formula/zsh-fast-syntax-highlighting
source $(brew --prefix)/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
# Fix 1-30 second freezes for the 'man' command... https://github.com/zdharma-continuum/fast-syntax-highlighting/issues/27
export FAST_HIGHLIGHT[chroma-man]=

# Enable https://formulae.brew.sh/formula/zsh-autosuggestions
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

##########
# HISTORY
##########

HISTSIZE=50000
SAVEHIST=50000

setopt INC_APPEND_HISTORY     # Immediately append to history file.
setopt EXTENDED_HISTORY       # Record timestamp in history.
# setopt HIST_EXPIRE_DUPS_FIRST # Expire duplicate entries first when trimming history.
setopt HIST_IGNORE_DUPS       # Dont record an entry that was just recorded again.
setopt HIST_IGNORE_ALL_DUPS   # Delete old recorded entry if new entry is a duplicate.
setopt HIST_FIND_NO_DUPS      # Do not display a line previously found.
setopt HIST_IGNORE_SPACE      # Dont record an entry starting with a space.
setopt HIST_SAVE_NO_DUPS      # Dont write duplicate entries in the history file.
# setopt SHARE_HISTORY          # Share history between all sessions.
# unsetopt HIST_VERIFY          # Execute commands using history (e.g.: using !$) immediately

#################
### Oh My Zsh ###
#################

ts Setup oh-my-zsh plugins

# Enable plugins.
plugins=(
  git
  docker
  ssh-agent
  kubectl
  brew
  history-substring-search
)

# Path to your oh-my-zsh installation.
export ZSH="${HOME}/.oh-my-zsh"

# Choose a theme.
ZSH_THEME=jnrowe
# 2025-05-12
#ZSH_THEME=sobole
#SOBOLE_THEME_MODE=dark

ts Load oh-my-zsh
source $ZSH/oh-my-zsh.sh
ts Load oh-my-zsh complete

############
### Apps ###
############

# Tell homebrew to not autoupdate every single time I run it (just once a week).
export HOMEBREW_AUTO_UPDATE_SECS=604800

# Lately some brew installed libraries are not found by python dependencies (zbar, cairosvg)
# Not sure what caused it but adding this fallback path fixes it, however it's apparently not recommended:
# https://stackoverflow.com/a/3172515
# Try it for now, revert in case of issues
export DYLD_FALLBACK_LIBRARY_PATH=$(brew --prefix)/lib

ts Setup pyenv

## Pyenv
PYENV_ROOT="${HOME}/.pyenv"
if [[ -d "$PYENV_ROOT" ]]; then
  pyenv () {
    echo "Lazy loading pyenv..."
    # set up shims path
    # Faster alternative to `eval "$(pyenv init --path)`
    if ! (($path[(Ie)${PYENV_ROOT}/bin])); then
      path[1,0]="${PYENV_ROOT}/bin"
    fi
    unfunction pyenv

    # initialize pyenv autocompletions
    eval "$(pyenv init -)"

    # initialize pyenv virtualenv
    eval "$(pyenv virtualenv-init -)"
    echo "Lazy loading pyenv complete"

    # Run original command
    pyenv "$@"
  }
fi

ts Setup nvm

## Node version manager
export NVM_DIR="$HOME/.nvm"
[ -d $NVM_DIR ] || mkdir $NVM_DIR
brew_prefix=$(brew --prefix)
nvm () {
  echo "Lazy loading nvm..."
  unfunction nvm
  [ -s "${brew_prefix}/opt/nvm/nvm.sh" ] && \. "${brew_prefix}/opt/nvm/nvm.sh"  # This loads nvm
  [ -s "${brew_prefix}/opt/nvm/etc/bash_completion.d/nvm" ] && \. "${brew_prefix}/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion
  # Run original command
  nvm "$@"
}

# Tell gpg-agent to manage this shell.
export GPG_TTY=$(tty)

ts Load fuzzy finder

# Enable fuzzy finder
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

ts compinit

fpath+=~/.zfunc; autoload -Uz compinit; compinit

ts Load orbstack
# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# Load direnv
ts Setup direnv hook
eval "$(direnv hook zsh)"
export DIRENV_WARN_TIMEOUT="1m"

# Bitwarden direnv lookup
export BW_VERBOSE=1

whatami=${(%):-%N}
ts "$whatami finished (sourced by $0)"
