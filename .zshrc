autoload colors; colors

# Use a file called .zshrc.local if present, to allow this machine to have its own overrides.
# ~/.zsh/.zshrc.local should be ignored in version control.
LOCAL_ZSHRC=~/.zsh/.zshrc.local
if [[ -f $LOCAL_ZSHRC ]]; then
	source $LOCAL_ZSHRC
fi

# Map (deactivated) caps lock to F18 (for Vim etc.)
# This used to be F19 but the IntelliJ Vim plugin wouldn't
# pick up function keys that high
xmodmap -e "keycode 66 = F8"

source ~/.profile
source ~/.zsh/completion.zsh
source ~/.zsh/termsupport.zsh
source ~/.zsh/.aliases

setopt complete_aliases

bindkey -e
#bindkey -v
#export KEYTIMEOUT=1

HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory extendedglob
unsetopt NOMATCH

g() {
  local dir
  dir=$(find ~/Projects/wirelesslogic -mindepth 1 -maxdepth 1 -type d -printf "%P\n" \
    | sort -u \
    | fzf -q "$1") &&
  cd ~/Projects/wirelesslogic/"$dir"
}

#kn="kubectl config set-context $(kubectl config current-context) --namespace"
ke() {
	kubectl -n $kubeNamespace exec -it $1 -- bash
}

autoload -Uz compinit
compinit

# Shortcut command for launching a resilient SSH session using autossh and tmux.
#t() {
#	autossh -t "$@" 'tmux attach || tmux new'
#}

function ocr() {
	convert $1 -resize 400% -type Grayscale /tmp/ocr_input.tif && tesseract -l eng /tmp/ocr_input.tif stdout
}

function gx() {
	command gitx . &
	command osascript -e "delay .5" -e "tell application \"GitX\" to activate"
}

export AUTOSSH_PORT=0
export AUTOSSH_GATETIME=0

a() {
	tr
	autossh "$@"
}

parse_git_branch() {
	git symbolic-ref --short HEAD 2> /dev/null || echo "*"
}

setopt prompt_subst
PROMPT='$host_color%m%{$reset_color%}:%c %{$fg[green]%}%n%{$fg[blue]%} %T%{$reset_color%} $(parse_git_branch) ${DOCKER_HOST#*@} $ '

precmd () {
	if [ -n "$TMUX" ]; then
		tmux set-window-option -q window-status-format "#I: ${PWD##/*/}"
		tmux set-window-option -q window-status-current-format "#I: ${PWD##/*/}"
	fi
}

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# asdf (installed via go install)
export PATH="$HOME/go/bin:$PATH"

# asdf completions
autoload -U compinit
compinit
() { source <(asdf completion zsh) } 2>/dev/null

# --- asdf init (robust) ---
# Pick the first asdf.sh that exists (git clone, apt, or brew paths)
for f in \
  "$HOME/.asdf/asdf.sh" \
  "/opt/asdf-vm/asdf.sh" \
  "/home/linuxbrew/.linuxbrew/opt/asdf/libexec/asdf.sh" \
  "/opt/homebrew/opt/asdf/libexec/asdf.sh"
do
  [ -f "$f" ] && . "$f" && break
done

# Put asdf shims/bin on PATH (uses default ASDF_DATA_DIR if not set)
export ASDF_DATA_DIR="${ASDF_DATA_DIR:-$HOME/.asdf}"
export PATH="$ASDF_DATA_DIR/bin:$ASDF_DATA_DIR/shims:$PATH"

# Optional completions (bash completions also work in zsh)
for f in \
  "$HOME/.asdf/completions/asdf.bash" \
  "/opt/asdf-vm/completions/asdf.bash" \
  "/home/linuxbrew/.linuxbrew/opt/asdf/libexec/completions/asdf.bash"
do
  [ -f "$f" ] && . "$f" && break
done
# --- end asdf init ---


#[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

