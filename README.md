# Kitty + tmux 配置

Ubuntu / Wayland 下使用的 Kitty + tmux 配置，包含 Catppuccin Mocha 主题、背景图片和会话/剪贴板脚本。不包含 zsh、Neovim 配置或插件。

## 文件

- `kitty/kitty.conf`、`kitty/catppuccin-mocha.conf`、`kitty/background.jpg`：Kitty 配置、主题和背景图。背景图使用相对于配置文件的路径。
- `tmux/tmux.conf`、`tmux/scripts/*.sh`：tmux 配置和被其调用的脚本。

## 安装

先备份自己已有的配置，再从仓库根目录执行：

```sh
mkdir -p ~/.config/kitty ~/.config/tmux/scripts
cp -a kitty/. ~/.config/kitty/
cp tmux/tmux.conf ~/.tmux.conf
cp -a tmux/scripts/. ~/.config/tmux/scripts/
```

首次打开新的 Kitty / tmux 服务会加载对应配置。已有 tmux 服务**不会自动重载**；在自行决定重载时，可执行 `tmux source-file ~/.tmux.conf`（或者按 `Ctrl+a`、`r`）。`history-limit 20000` 只适用于新窗口，旧窗口的历史上限不会自动改变。

## 依赖及快捷键

需要 Kitty、tmux、bash；Wayland 剪贴板建议安装 `wl-clipboard`（`wl-copy`、`wl-paste`），脚本也提供 X11 工具及 tmux 内部缓冲区的回退路径。字体使用 JetBrainsMono Nerd Font Mono；动态强调色可通过 `TMUX_THEME_COLOR` 指定，默认是 Mocha 蓝色。

- tmux 前缀：`Ctrl+a`；`|`、`-`、`c` 在当前目录新建窗格或窗口。
- `Alt+1`～`Alt+9`：切换当前会话内的窗口；`Ctrl+a`、`F1`～`F5`：切换会话。
- `Ctrl+a`、`.`：重命名会话；`<` / `>`：调整会话顺序；数字：移动窗口到对应会话。
- 复制模式：`v` 选取、`y` 复制；`Ctrl+a`、`P`：粘贴系统剪贴板。
- `Ctrl+a`、`N`：切换 opencode 提醒选项。

Catppuccin Mocha 主题来源：[catppuccin/kitty](https://github.com/catppuccin/kitty)，许可见 `kitty/LICENSE.catppuccin`。
