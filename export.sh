#!/usr/bin/env bash
set -euo pipefail

DEST="${1:-$HOME/dotfiles}"
CUSTOM="$HOME/.oh-my-zsh/custom"

mkdir -p "$DEST/kitty" "$DEST/oh-my-zsh"

# --- Kitty ---
if [ -d ~/.config/kitty ]; then
  cp -r ~/.config/kitty/. "$DEST/kitty/"
else
  echo "Aviso: no existe ~/.config/kitty"
fi

# --- Zsh / Oh My Zsh ---
[ -f ~/.zshrc ]    && cp ~/.zshrc    "$DEST/oh-my-zsh/zshrc"
[ -f ~/.p10k.zsh ] && cp ~/.p10k.zsh "$DEST/oh-my-zsh/p10k.zsh"

# Plugins y temas de terceros: si son repos git, solo guardo la URL
# (se clonan en la máquina nueva); si son carpetas propias, las copio.
REPOS="$DEST/oh-my-zsh/custom-repos.txt"
: > "$REPOS"

for kind in plugins themes; do
  [ -d "$CUSTOM/$kind" ] || continue
  for d in "$CUSTOM/$kind"/*/; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    [ "$name" = "example" ] && continue
    if [ -d "$d/.git" ]; then
      url="$(git -C "$d" remote get-url origin 2>/dev/null || true)"
      [ -n "$url" ] && echo "$kind $name $url" >> "$REPOS"
    else
      mkdir -p "$DEST/oh-my-zsh/custom/$kind"
      cp -r "$d" "$DEST/oh-my-zsh/custom/$kind/"
    fi
  done
  # Archivos sueltos (por ejemplo un tema .zsh-theme propio)
  for f in "$CUSTOM/$kind"/*; do
    [ -f "$f" ] || continue
    mkdir -p "$DEST/oh-my-zsh/custom/$kind"
    cp "$f" "$DEST/oh-my-zsh/custom/$kind/"
  done
done

# Archivos .zsh sueltos en custom/ (alias, funciones...)
for f in "$CUSTOM"/*.zsh; do
  [ -f "$f" ] || continue
  mkdir -p "$DEST/oh-my-zsh/custom"
  cp "$f" "$DEST/oh-my-zsh/custom/"
done

# --- .gitignore ---
cat > "$DEST/.gitignore" <<'EOF'
*.local
.DS_Store
EOF

# --- Resumen ---
echo
echo "Exportado en: $DEST"
echo "Tema:     $(grep -E '^ZSH_THEME=' ~/.zshrc || echo 'no definido')"
echo "Plugins:  $(grep -E '^plugins=' ~/.zshrc || echo 'no definido')"
echo "Fuente:   $(grep -E '^font_family' ~/.config/kitty/kitty.conf 2>/dev/null || echo 'no definida')"
echo
echo "Repos de terceros detectados (custom-repos.txt):"
cat "$REPOS"
echo
echo "Posibles secretos en el zshrc exportado (revísalos antes de subir):"
grep -nEi 'token|secret|api[_-]?key|password|passwd' "$DEST/oh-my-zsh/zshrc" || echo "  ninguno encontrado"
