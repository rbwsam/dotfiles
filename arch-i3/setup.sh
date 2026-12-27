#!/bin/bash

# Exit on error
set -e

# Get the script dir
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Configure X11
sudo cp $SCRIPT_DIR/xorg.conf.d/* /etc/X11/xorg.conf.d/

# Create directories
mkdir -p ~/bin ~/tmp ~/Downloads

# Install packages
sudo pacman -Sy --needed i3 dmenu xss-lock i3lock dex xorg-xset xorg-xrdb xorg-xrandr xorg-xprop autorandr htop xsel xclip iotop sysstat vim curl git git-delta bat jq go ttf-inconsolata qbittorrent vlc chromium gimp fwupd udisks2 acpi bash-completion alacritty tmux brightnessctl pulsemixer man gnome-screenshot fuse2 libappindicator-gtk3 noto-fonts noto-fonts-emoji noto-fonts-cjk unzip openssh x11-ssh-askpass pigz rsync uv lsd ttf-firacode-nerd calc android-file-transfer httpie ripgrep dosfstools exfatprogs bind ncdu csvlens base-devel xdotool direnv xorg-xsetroot tree gnome-keyring libsecret btop picom

# Dark mode in gsettings
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

# Enable ssh agent
systemctl --user enable --now ssh-agent

# Configure bash
cp $SCRIPT_DIR/.sam.sh ~/
grep -qxF "source ~/.sam.sh" ~/.bashrc || echo -e "\nsource ~/.sam.sh" >> ~/.bashrc

# Configure git
cp $SCRIPT_DIR/.gitignoreglobal ~/
cp $SCRIPT_DIR/.gitconfig ~/

# Configure everything else
cp -r $SCRIPT_DIR/.ssh ~/
cp -r $SCRIPT_DIR/.xinitrc ~/
cp -r $SCRIPT_DIR/.Xresources ~/
cp -r $SCRIPT_DIR/.tmux.conf ~/
cp -r $SCRIPT_DIR/.tmux ~/
cp -r $SCRIPT_DIR/.config ~/
cp -r $SCRIPT_DIR/.claude ~/

# Install yay
if ! command -v yay &> /dev/null; then
  mkdir -p ~/tmp/yay
  pushd ~/tmp/yay
  curl -O https://aur.archlinux.org/cgit/aur.git/snapshot/yay.tar.gz
  tar -xf yay.tar.gz
  cd yay
  makepkg -si --needed
  popd
  yay --version
  rm -rf ~/tmp/yay
fi

