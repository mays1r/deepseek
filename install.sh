#!/usr/bin/env bash
set -euo pipefail
sudo pacman -S --needed --noconfirm niri quickshell-git kitty fuzzel swaync \
  starship fastfetch hyprlock hypridle papirus-icon-theme \
  ttf-jetbrains-mono-nerd ttf-inter adw-gtk-theme qt6ct kvantum \
  grim slurp wl-clipboard polkit-kde-agent
DOT="$PWD"
BK="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BK"
lnk() { [ -e "$2" ] || [ -L "$2" ] && mv "$2" "$BK/$(basename "$2")-$$" || true; mkdir -p "$(dirname "$2")"; ln -sfn "$1" "$2"; }
lnk "$DOT/niri"          "$HOME/.config/niri"
lnk "$DOT/quickshell"    "$HOME/.config/quickshell"
lnk "$DOT/kitty"         "$HOME/.config/kitty"
lnk "$DOT/fuzzel"        "$HOME/.config/fuzzel"
lnk "$DOT/swaync"        "$HOME/.config/swaync"
lnk "$DOT/fastfetch"     "$HOME/.config/fastfetch"
lnk "$DOT/starship.toml" "$HOME/.config/starship.toml"
chmod +x "$DOT/quickshell/scripts/stats.sh"
mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
cp "$DOT/gtk/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
cp "$DOT/gtk/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
cp "$DOT/gtk/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' || true
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || true
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
gsettings set org.gnome.desktop.interface font-name 'Inter 10' || true
echo "✓ Готово. Бэкап: $BK. Перелогинься в niri."
