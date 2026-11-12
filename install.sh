#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d%H%M%S)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# 1. Instalar Kitty, Zsh y los plugins que se cargan desde /usr/share
echo ">> Instalando paquetes..."
if command -v pacman >/dev/null; then
  sudo pacman -S --needed --noconfirm kitty zsh git curl \
    zsh-syntax-highlighting zsh-autosuggestions
elif command -v apt >/dev/null; then
  sudo apt update
  sudo apt install -y kitty zsh git curl \
    zsh-syntax-highlighting zsh-autosuggestions
elif command -v dnf >/dev/null; then
  sudo dnf install -y kitty zsh git curl \
    zsh-syntax-highlighting zsh-autosuggestions
else
  echo "Gestor de paquetes no soportado" >&2
  exit 1
fi

# 2. Backup de lo que ya exista
echo ">> Backup en $BACKUP"
mkdir -p "$BACKUP"
[ -d ~/.config/kitty ] && cp -r ~/.config/kitty "$BACKUP/kitty"
[ -f ~/.zshrc ]        && cp ~/.zshrc "$BACKUP/zshrc"

# 3. Oh My Zsh (sin tocar el zshrc ni lanzar zsh todavía)
if [ ! -d ~/.oh-my-zsh ]; then
  echo ">> Instalando Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# 4. Plugin externo (el resto vienen con oh-my-zsh o con el paquete del sistema)
echo ">> Instalando plugins..."
[ -d "$ZSH_CUSTOM/plugins/zsh-shift-select" ] || \
  git clone --depth=1 https://github.com/jirutka/zsh-shift-select \
    "$ZSH_CUSTOM/plugins/zsh-shift-select"

# 5. Aplicar la configuración
echo ">> Aplicando configuración..."
mkdir -p ~/.config
rm -rf ~/.config/kitty
cp -r "$DOTFILES/kitty" ~/.config/kitty
cp "$DOTFILES/zshrc" ~/.zshrc

# 6. Kitty usa zsh (solo añade la línea si no hay ya un "shell" definido)
if ! grep -qE '^\s*shell\s' ~/.config/kitty/kitty.conf; then
  printf '\n# Shell por defecto\nshell zsh\n' >> ~/.config/kitty/kitty.conf
fi

# 7. Zsh como shell por defecto del sistema
if [ "$(basename "$SHELL")" != "zsh" ]; then
  echo ">> Cambiando shell por defecto a zsh..."
  chsh -s "$(command -v zsh)"
fi

echo
echo "Listo. Backup en $BACKUP"
echo "Cierra sesión y vuelve a entrar (o abre Kitty de nuevo) para aplicar todo."
