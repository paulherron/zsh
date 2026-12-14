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
#xmodmap -e "keycode 66 = F8"

[[ -r ~/.profile ]] && source ~/.profile
[[ -r ~/.zsh/completion.zsh ]] && source ~/.zsh/completion.zsh
[[ -r ~/.zsh/termsupport.zsh ]] && source ~/.zsh/termsupport.zsh
[[ -r ~/.zsh/.aliases ]] && source ~/.zsh/.aliases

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
	dir=$(print -l ~/Projects/wirelesslogic/*(/N:t) | sort -u | fzf -q "$1") &&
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
		# rename-window turns automatic-rename off for that window; unlike allow-rename,
		# tmux-resurrect saves and restores it, so manual names survive a reboot
		local label="${PWD##/*/}"
		[ "$(tmux show-window-options -t "$TMUX_PANE" -v automatic-rename)" = off ] && label="#W"
		tmux set-window-option -t "$TMUX_PANE" -q window-status-format "#I: $label"
		tmux set-window-option -t "$TMUX_PANE" -q window-status-current-format "#I: $label"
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

export PATH=/Users/paulh/Projects/wirelesslogic/simpro-k8s-helm/bin:$PATH
/Users/paulh/Projects/wirelesslogic/simpro-k8s-helm/cluster-bin/k8s-switch --shell-init >/tmp/k8s-switch.87625 && source /tmp/k8s-switch.87625 && rm -f /tmp/k8s-switch.87625
export PATH="/opt/homebrew/opt/node@24/bin:$PATH"
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

export PATH="/Users/paulh/.local/bin:$PATH"
export ANTHROPIC_MODEL=opus

export NODE_EXTRA_CA_CERTS=~/certs/wl-local-internal-ca.pem
