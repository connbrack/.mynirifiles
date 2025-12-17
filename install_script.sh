
# Install fira nerd font
sudo dnf copr enable aquacash5/nerd-fonts
sudo dnf install fira-code-nerd-fonts
fc-cache -fv

# bluetooth
sudo dnf install blueman

# noctalia-shell
mkdir -p ~/.config/quickshell/noctalia-shell && curl -sL https://github.com/noctalia-dev/noctalia-shell/releases/latest/download/noctalia-latest.tar.gz | tar -xz --strip-components=1 -C ~/.config/quickshell/noctalia-shell

