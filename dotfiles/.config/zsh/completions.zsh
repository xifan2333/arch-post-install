# Load zsh-completions
if [ -d /usr/share/zsh/site-functions ]; then
    fpath=(/usr/share/zsh/site-functions $fpath)
fi

# Initialize completion system (rebuild dump at most once every 24 hours)
autoload -Uz compinit
_zsh_cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[ -d "$_zsh_cache_dir" ] || mkdir -p "$_zsh_cache_dir"
_zcompdump="$_zsh_cache_dir/zcompdump"
if [ -f "$_zcompdump" ] && [ -n "$(find "$_zcompdump" -mmin -1440 2>/dev/null)" ]; then
    compinit -C -d "$_zcompdump"
else
    compinit -d "$_zcompdump"
fi
unset _zsh_cache_dir _zcompdump
