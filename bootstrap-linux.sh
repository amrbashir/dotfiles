#!/bin/bash
set -eo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1

# TODO: add packages installation

# Function to create symlink for config files
# Arguments:
#   $1 - source file path
#   $2 - target directory path
#   $3 - target file or directory name
#   --chmod MODE - target directory permissions (optional, after $3)
symlink_config() {
    mkdir -p "$2"
    if [[ "${4:-}" == --chmod ]]; then
        chmod "$5" "$2"
    fi
    rm -rf "$2$3"
    ln -sf "$1" "$2$3"
}

link_configs() {
    symlink_config "$SCRIPT_DIR/linux/rofi" "$HOME/.config/" "rofi"
    symlink_config "$SCRIPT_DIR/linux/paru.conf" "$HOME/.config/paru/" "paru.conf"
    symlink_config "$SCRIPT_DIR/shared/starship.toml" "$HOME/.config/" "starship.toml"
    symlink_config "$SCRIPT_DIR/unix/.zshenv" "$HOME/" ".zshenv"
    symlink_config "$SCRIPT_DIR/unix/.zshrc" "$HOME/" ".zshrc"
    symlink_config "$SCRIPT_DIR/unix/.gitconfig" "$HOME/" ".gitconfig"
    symlink_config "$SCRIPT_DIR/unix/.tmux.conf" "$HOME/" ".tmux.conf"
    symlink_config "$SCRIPT_DIR/shared/ssh_config" "$HOME/.ssh/" "config" --chmod 700
}

enable_ssh_agent() {
    symlink_config "$SCRIPT_DIR/linux/ssh-add-keys.service" "$HOME/.config/systemd/user/" "ssh-add-keys.service"

    systemctl --user daemon-reload
    systemctl --user enable --now ssh-agent.socket
    systemctl --user enable ssh-add-keys.service
    systemctl --user restart ssh-add-keys.service
}

extend_path() {
    echo "export PATH=\"$SCRIPT_DIR/unix/scripts:\$PATH\"" >> "$HOME/.zprofile"
    echo "export PATH=\"$SCRIPT_DIR/shared/scripts:\$PATH\"" >> "$HOME/.zprofile"
    echo "export PATH=\"$HOME/.local/bin:\$PATH\"" >> "$HOME/.zprofile"
}

cat <<'MENU'
[0] Run all
[1] Link configuration files
[2] Enable SSH agent services
[3] Extend PATH
MENU

while true; do
    printf 'Choose a step: '
    if ! IFS= read -r choice; then
        printf '\nNo step selected.\n' >&2
        exit 1
    fi

    case "$choice" in
        0)
            link_configs
            enable_ssh_agent
            extend_path
            ;;
        1) link_configs ;;
        2) enable_ssh_agent ;;
        3) extend_path ;;
        *)
            printf 'Enter a number from 0 to 3.\n' >&2
            continue
            ;;
    esac
    break
done
