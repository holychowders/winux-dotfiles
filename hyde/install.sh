#!/usr/bin/env bash
set -Eeuo pipefail

######################################################################
## Globals
######################################################################

DOTS_DIR="$HOME/docs/cs/winux-dotfiles"
FLATHUB_USER_PACKAGES=(
    com.bitwarden.desktop
    com.discordapp.Discord
)
CARGO_PACKAGES=(
    #zshrs # zsh (kind of) language server required for nvim
)
PACMAN_PACKAGES=(
    # Optional: git-filter-repo gitleaks ccache

    # CS
    git git-delta git-lfs # Git
    nasm clang cmake ninja make gdb cgdb rustup go python mingw-w64-gcc # Compilers, debuggers, etc
    cloc shellcheck shfmt stylua prettier taplo-cli # Formatters, linters, etc
    qemu-desktop libvirt virt-manager dnsmasq iptables-nft edk2-ovmf swtpm # Virtualization

    lynis arch-audit clamav wireshark-cli # Security
    yazi neovim tmux trash-cli man-db man-pages moreutils steam btop nvtop # Misc
    ffmpeg yt-dlp python-curl_cffi mpv qbittorrent kiwix-desktop # Misc: media
    npm cargo-binstall flatpak # Package managers
)

######################################################################
## Main
######################################################################

main() {
    printf "[INFO] Running %s\n" "$0"

    # Pre-checks
    ensure_no_sudo
    ensure_no_args "$@"

    # Installation
    make_dirs

    # Install Packages and Applications
    install_pacman_packages
    install_cargo_packages
    install_flatpak_packages
    install_apps_from_source
    install_tmux_plugin_manager

    # Configure fonts
    configure_fonts

    # Configure dotfiles
    configure_kitty_dotfiles
    configure_hyde_dotfiles
    configure_hyprland_dotfiles
    configure_zsh_dotfiles
    configure_git_dotfiles
    configure_nvim_dotfiles
    configure_yazi_dotfiles
    configure_npm_dotfiles
    configure_tmux_dotfiles
    configure_gdb_dotfiles
    configure_cgdb_dotfiles
    configure_htop_dotfiles
    configure_yt_dlp_dotfiles
    configure_mpv_dotfiles

    # Finish
    printf '[DONE] All done.\n'
    exit 0
}

######################################################################
## Core Functions
######################################################################

ensure_no_sudo() {
    if ((EUID == 0)); then
        printf '[FAIL] This utility should not be run as superuser. Exiting.\n' >&2
        exit 1
    fi
}

ensure_no_args() {
    if (($# > 0)); then
        printf '[FAIL] This utility takes no arguments. Exiting.\n' >&2
        exit 1
    fi
}

make_dirs() {
    printf '[NEXT] Creating basic directories.\n'
    mkdir -p "$HOME"/.config \
        "$HOME"/docs/ \
        "$HOME"/docs/cs \
        "$HOME"/docs/cs/oss \
        "$HOME"/docs/downloads \
        "$HOME"/.local/bin \
        "$HOME"/.local/share
    printf '[DONE] Finished creating basic directories.\n'
}

install_pacman_packages() {
    printf '[NEXT] Upgrading Pacman packages.\n'
    sudo pacman -Syu
    printf '[DONE] Finished upgrading Pacman packages.\n'

    if ((${#PACMAN_PACKAGES[@]} == 0)); then
        return 0
    fi

    printf '[NEXT] Installing Pacman packages.\n'
    sudo pacman -S --needed --noconfirm -- "${PACMAN_PACKAGES[@]}"
    sudo systemctl enable --now libvirtd.socket
    rustup default stable
    rustup toolchain install nightly-x86_64-unknown-linux-gnu
    printf '[DONE] Finished installing Pacman packages.\n'
}
install_cargo_packages() {
    if ((${#CARGO_PACKAGES[@]} == 0)); then
        return 0
    fi
    printf '[NEXT] Installing Cargo packages.\n'
    cargo binstall --no-confirm --only-signed -- "${CARGO_PACKAGES[@]}"
    printf '[DONE] Finished installing Cargo packages.\n'
}
install_flatpak_packages() {
    if ((${#FLATHUB_USER_PACKAGES[@]} == 0)); then
        return 0
    fi
    printf '[NEXT] Installing Flatpak packages.\n'
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    flatpak install --or-update --user -y flathub -- "${FLATHUB_USER_PACKAGES[@]}"
    printf '[DONE] Finished installing Flatpak packages.\n'
}
install_apps_from_source() {
    printf '[NEXT] Installing applications from source.\n'
    _install_raddbg_from_source
    _install_gf2_from_source
    printf '[DONE] Finished installing applications from source.\n'
}
install_tmux_plugin_manager() {
    printf '[NEXT] Installing TMUX Plugin Manager.\n'
    mkdir -p "$HOME/.tmux/plugins"
    local tpm_dir="$HOME/.tmux/plugins/tpm"
    if [[ -d "$tpm_dir" ]]; then
        printf "[SKIP] Directory exists: %s.\n" "$tpm_dir"
        return 0
    fi
    git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
    printf '[DONE] Finished installing TMUX Plugin Manager.\n'
}

configure_fonts() {
    printf '[NEXT] Configuring fonts.\n'
    cp -r "$DOTS_DIR/common/fonts/." "$HOME/.local/share/fonts"
    fc-cache -f
    printf '[DONE] Finished configuring fonts.\n'
}

configure_kitty_dotfiles() {
    printf '[NEXT] Configuring Kitty dotfiles.\n'
    local config='.config/kitty/kitty.conf'
    _create_symlink "$DOTS_DIR/hyde/home/$config" "$HOME/$config"
    printf '[DONE] Finished configuring Kitty dotfiles.\n'
}
configure_hyde_dotfiles() {
    printf '[NEXT] Configuring HyDE dotfiles.\n'
    local configs=(
        '.config/hyde/config.toml'
        '.config/hyde/themes/HolyChowders/hypr.theme'
        '.config/hyde/themes/HolyChowders/kitty.theme'
        '.config/hyde/themes/HolyChowders/rofi.theme'
        '.config/hyde/themes/HolyChowders/waybar.theme'
    )
    local config
    for config in "${configs[@]}"; do
        _create_symlink "$DOTS_DIR/hyde/home/$config" "$HOME/$config"
    done
    printf '[DONE] Finished configuring HyDE dotfiles.\n'
}
configure_hyprland_dotfiles() {
    printf '[NEXT] Configuring Hyprland dotfiles.\n'

    local configs=(
        '.config/hypr/hyprland.lua'
        '.config/hypr/hypridle.conf'
        '.config/hypr/hyprlock/holychowders.conf'
    )
    local config
    for config in "${configs[@]}"; do
         _create_symlink "$DOTS_DIR/hyde/home/$config" "$HOME/$config"
    done

    hyde-shell animations --set Minimal-2 # Set Hyprland animation profile

    printf '[DONE] Finished configuring Hyprland dotfiles.\n'
}
configure_zsh_dotfiles() {
    printf '[NEXT] Configuring Zsh dotfiles.\n'
    local configs=(
        '.config/zsh/.zshrc'
        '.config/zsh/user.zsh'
    )
    local config
    for config in "${configs[@]}"; do
         _create_symlink "$DOTS_DIR/hyde/home/$config" "$HOME/$config"
    done
    printf '[DONE] Finished configuring Zsh dotfiles.\n'
}
configure_git_dotfiles() {
    printf '[NEXT] Configuring Git dotfiles.\n'
    local configs=(
        'themes.gitconfig'
        '.gitconfig'
    )
    local config
    for config in "${configs[@]}"; do
         _create_symlink "$DOTS_DIR/common/home/$config" "$HOME/$config"
    done
    printf '[DONE] Finished configuring Git dotfiles.\n'
}
configure_nvim_dotfiles() {
    printf '[NEXT] Configuring NeoVIM dotfiles.\n'
    _create_symlink "$DOTS_DIR/common/home/.config/nvim" "$HOME/.config/nvim"
    printf '[DONE] Finished configuring NeoVIM dotfiles.\n'
}
configure_yazi_dotfiles() {
    printf '[NEXT] Configuring Yazi dotfiles.\n'
    _create_symlink "$DOTS_DIR/common/yazi" "$HOME/.config/yazi"
    ya pkg install > /dev/null
    printf '[DONE] Finished configuring Yazi dotfiles.\n'
}
configure_npm_dotfiles() {
    printf '[NEXT] Configuring NPM dotfiles.\n'
    _create_symlink "$DOTS_DIR/common/home/.npmrc" "$HOME/.npmrc"
    printf '[DONE] Finished configuring NPM dotfiles.\n'
}
configure_tmux_dotfiles() {
    printf '[NEXT] Configuring TMUX dotfiles.\n'
    _create_symlink "$DOTS_DIR/hyde/home/.tmux.conf" "$HOME/.tmux.conf"
    printf '[DONE] Finished configuring TMUX dotfiles.\n'
}
configure_gdb_dotfiles() {
    printf '[NEXT] Configuring GDB dotfiles.\n'
    _create_symlink "$DOTS_DIR/hyde/home/.gdbinit" "$HOME/.gdbinit"
    printf '[DONE] Finished configuring GDB dotfiles.\n'
}
configure_cgdb_dotfiles() {
    printf '[NEXT] Configuring CGDB dotfiles.\n'
    mkdir -p "$HOME"/.cgdb
    _create_symlink "$DOTS_DIR/hyde/home/.cgdb/cgdbrc" "$HOME/.cgdb/cgdbrc"
    printf '[DONE] Finished configuring CGDB dotfiles.\n'
}
configure_htop_dotfiles() {
    printf '[NEXT] Configuring htop dotfiles.\n'
    mkdir -p "$HOME"/.config/htop
    _create_symlink "$DOTS_DIR/hyde/home/.config/htop/htoprc" "$HOME/.config/htop/htoprc"
    printf '[DONE] Finished configuring htop dotfiles.\n'
}
configure_yt_dlp_dotfiles() {
    printf '[NEXT] Configuring yt-dlp dotfiles.\n'
    mkdir -p "$HOME"/.config/yt-dlp
    _create_symlink "$DOTS_DIR/hyde/home/.config/yt-dlp/config" "$HOME/.config/yt-dlp/config"
    printf '[DONE] Finished configuring yt-dlp dotfiles.\n'
}
configure_mpv_dotfiles() {
    printf '[NEXT] Configuring mpv dotfiles.\n'
    mkdir -p "$HOME"/.config/mpv
    _create_symlink "$DOTS_DIR/hyde/home/.config/mpv" "$HOME/.config/mpv"
    printf '[DONE] Finished configuring mpv dotfiles.\n'
}

######################################################################
## Helpers
######################################################################

_create_symlink() {
    local src="$1" dst="$2" answer

    if [[ ! -e "$src" ]]; then
        printf "[FAIL] Config does not exist: %s.\n" "$src"
        return 1
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        read -r -p "[CONF] OVERWRITE $dst? [y/N] " answer
        if [[ "$answer" != [yY] ]]; then
            printf "[SKIP] Skipped %s.\n" "$dst"
        fi
    fi

    rm -rf -- "$dst"
    ln -sT -- "$src" "$dst"
}

_install_raddbg_from_source() {
    local project_dir="$HOME/docs/cs/oss/raddebugger"
    # FIXME: Maybe don't cancel this installation unit just because of this.
    if [[ -d "$project_dir" ]]; then
        printf "[SKIP] Source directory exists for RAD Debugger: %s.\n" "$project_dir"
        return 0
    fi

    printf '[NEXT] Installing RAD Debugger from source.\n'

    # Dependencies
    git clone https://github.com/EpicGames/raddebugger.git "$project_dir"
    sudo pacman -S --needed --noconfirm clang llvm
    sudo pacman -S --needed --noconfirm freetype2 libx11 libxext libxfixes libxrandr libglvnd

    # Build
    pushd "$project_dir"
    ./build.sh release
    popd

    # Symlinks
    _create_symlink "$project_dir/build/raddbg" "$HOME/.local/bin/raddbg"
    _create_symlink "$DOTS_DIR/hyde/home/.local/share/applications/raddbg.desktop" "$HOME/.local/share/applications/raddbg.desktop"

    # Finish
    printf '[DONE] Finished installing RAD Debugger from source.\n'
}
_install_gf2_from_source() {
    local project_dir="$HOME/docs/cs/oss/gf"
    # FIXME: Maybe don't cancel this installation unit just because of this.
    if [[ -d "$project_dir" ]]; then
        printf "[SKIP] Source directory exists for gf2: %s.\n" "$project_dir"
        return 0
    fi

    printf '[NEXT] Installing gf2 from source.\n'

    git clone https://github.com/nakst/gf.git "$HOME/docs/cs/oss/gf"
    pushd "$HOME/docs/cs/oss/gf"
    ./build.sh
    popd

    _create_symlink "$HOME/docs/cs/oss/gf/gf2" "$HOME/.local/bin/gf2"
    _create_symlink "$DOTS_DIR/hyde/home/.local/share/applications/gf2.desktop" "$HOME/.local/share/applications/gf2.desktop"

    printf '[DONE] Finished installing gf2 from source.\n'
}

######################################################################
## Launch
######################################################################

main "$@"
