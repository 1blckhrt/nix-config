# List available commands
_default:
    @just --list

# Setup a system for the first time
bootstrap:
    nix run home-manager/release-26.05 -- switch --flake ~/nix-config#pc

# Commit changes
commit:
    nix fmt
    git add -A
    nix flake check
    convco commit

# Start development shell
dev:
    nix develop

# Switch default shell to ZSH. Requires sudo access
switch-shell:
    @echo "This will ask you for your sudo password. Afterwards, you will need to reboot to have the changes applied."
    @echo "/home/blckhrt/.nix-profile/bin/zsh" | sudo tee -a /etc/shells
    @chsh --shell /home/blckhrt/.nix-profile/bin/zsh

# Setup Sway desktop entry
setup-wm:
  @printf '[Desktop Entry]\nName=Sway (Nix)\nComment=Sway Wayland session\nExec=/home/blckhrt/.nix-profile/bin/sway --unsupported-gpu\nType=Application\n' | sudo tee /usr/share/wayland-sessions/sway.desktop
