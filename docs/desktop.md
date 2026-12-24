# Desktop

Hyprland on Wayland, configured in Lua: `hypr/.config/hypr/hyprland.lua`. `Super+Shift+/` shows every shortcut, read from that file.

| Part | Uses | Config |
|---|---|---|
| Bar | waybar, Embark theme | `waybar/.config/waybar/` |
| Terminal | Alacritty | `alacritty/.config/alacritty/` |
| Launchers | wofi (`Super+R`), walker (`Super+Space`), rofi (`Super+Shift+R`) | `walker/`, `rofi/` |
| Wallpaper | hyprpaper, picked with waypaper (`Super+W`) | `waypaper/` |
| Files, notifications | Thunar, dunst | |
| Font | Iosevka Nerd Font | installed by `install.sh` |
| Keyboard | kanata | `kanata/.config/kanata/kanata.kbd` |

## Shortcuts

| Key | Does |
|---|---|
| `Super+Q` / `Super+E` / `Super+B` | Terminal / files / browser |
| `Super+arrows` | Move focus; with `Shift`, swap windows; with `Ctrl`, resize |
| `Super+F` / `Super+V` | Fullscreen / float |
| `Super+S` | Scratch workspace; with `Shift`, send the window there |
| `Super+Shift+V` | Clipboard history |
| `Super+Print` | Copy a screenshot of a region; with `Shift`, annotate it |
| `Super+L` / `Super+Escape` | Lock / power menu |

## Keyboard

kanata keeps QWERTY and adds a job to three keys: Caps Lock is `Esc` when tapped and `Ctrl` when held, Space held is a symbol
layer, and Right Alt tapped is `Ctrl-a`, the tmux prefix.

## Starting it next to another desktop

`bash/.bash_profile` wraps `Hyprland` to give it an invalid `WAYLAND_DISPLAY`. Without that, starting it while GNOME runs on another
console opens a phantom second output inside the GNOME session.

## VS Code

Not stowed or installed: it runs on Windows and reaches the dev containers over Remote-SSH. Copy `settings.json` and
`keybindings.json` from `vscode/.config/Code/User/` to `%APPDATA%\Code\User\`, install Iosevka Nerd Font, and install the
extensions in `packages/vscode.txt` with `code --install-extension <id>`.
