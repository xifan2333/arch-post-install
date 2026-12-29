# fzf - fuzzy finder
if [ -f /usr/share/fzf/key-bindings.zsh ]; then
    source /usr/share/fzf/key-bindings.zsh
fi
if [ -f /usr/share/fzf/completion.zsh ]; then
    source /usr/share/fzf/completion.zsh
fi

# Cache static tool init scripts in $XDG_CACHE_HOME/zsh (regenerated when binary updates)
_zsh_init_cache() {
    local name="$1"
    shift
    local bin cache dir
    bin=$(command -v "$name" 2>/dev/null) || return 0
    dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
    [ -d "$dir" ] || mkdir -p "$dir"
    cache="$dir/$name.zsh"
    if [ ! -s "$cache" ] || [ "$bin" -nt "$cache" ]; then
        "$name" "$@" >"$cache.tmp" && mv -f "$cache.tmp" "$cache"
    fi
    source "$cache"
}

# mise (development environment manager)
if command -v mise &>/dev/null; then
    eval "$(mise activate zsh)"
fi

# starship prompt
_zsh_init_cache starship init zsh

# zoxide - smarter cd
_zsh_init_cache zoxide init zsh

unset -f _zsh_init_cache
