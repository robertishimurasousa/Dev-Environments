#!/bin/sh
# Run as the remote user after the base image and all features are ready.
set -eu
for shell in bash zsh; do
    command -v "$shell" >/dev/null || continue
    rc="$HOME/.${shell}rc"
    if ! grep -qF '# dev-environments: Oh My Posh' "$rc" 2>/dev/null; then
        cat >> "$rc" <<END

# dev-environments: Oh My Posh
if [[ \$- == *i* && \$TERM != dumb && -z \$DISABLE_DEV_PROMPT ]]; then
    eval "\$(oh-my-posh init $shell --config /usr/local/share/dev-prompt/curso.omp.json)"
fi
END
    fi
done
