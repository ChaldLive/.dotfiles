# zoxide — reuse Omarchy's existing initialisation
if declare -F z >/dev/null; then
    alias cd='z'
    alias cdi='zi'
fi

# Atuin — shell history
if command -v atuin >/dev/null 2>&1; then
    eval "$(atuin init bash --disable-up-arrow)"
fi

# vim: set ft=bash:
