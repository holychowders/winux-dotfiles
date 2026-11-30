# HyDE Arch Dotfiles

Understand that these selections were made with my own personal preferences and usage patterns in mind. Don't blindly copy it.

## Setup

- Install Arch using `archinstall`
  - Selections: minimal profile; systemd-boot; LUKS2; UKI disabled, Btrfs; linux (primary) and linux-lts (fallback); ZRAM+LZ4; Snapper; PipeWire; NetworkManager; multilib; powerprofilesctl; all additional fonts; holychowders with sudo
    - Additional packages: git, base-devel, intel-ucode, linux-headers, linux-lts-headers
- Install HyDE
  - Selections:
- Run `install.sh`

## Post-Install Configuration

(This section may include things that should have been configured early during the installation)

- Configure ZRAM to use half of RAM and SSD-backed swap to use 16GiB

## Todo

- more detailed required setup steps
- font selection
- vim-style wm keybinds
- track /etc/pacman.conf?

## Resources

[HyDE](https://github.com/HyDE-Project/HyDE)
