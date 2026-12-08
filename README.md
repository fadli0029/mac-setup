# mac-setup

Terminal and editor configuration for a company-issued MacBook Air, ported in December 2026 from an Arch Linux desktop. The Mac is used mainly for writing code. Builds, compiling and deploys run on Linux servers reached over ssh, so this repo has no local build tooling.

This repo is public. Never commit anything company-specific to it: internal hostnames, paths, tool names, style guides or credentials. Make company-specific changes on the Mac only, and do not push from the Mac. A general fix found on the Mac gets made on the Linux PC and pushed from there.

`config/nvim` is based on [jdhao/nvim-config](https://github.com/jdhao/nvim-config) (MIT license, kept in `config/nvim/LICENSE`).

## Source machine

The configs were written for and used on this machine. Versions are from the day of the port.

| Item | Value |
|---|---|
| OS | Arch Linux (rolling), kernel 7.2.11, x86_64 |
| GPU | NVIDIA |
| Desktop | Hyprland 0.56.2 on Wayland |
| Terminal | kitty 0.49.2 |
| Shell | zsh 5.9.2 with zinit |
| Editor | Neovim 0.12.6 with lazy.nvim |
| C/C++ compiler | clang 23.1.3 |
| Other tools | yazi 26.9.1, starship 1.27.0, eza 0.23.5, bat 0.26.1, fzf 0.74.5, fd 10.5.0, ripgrep 15.2.0, zoxide 0.10.0, btop 1.4.7, delta 0.20.1, lazygit 0.66.2, glow 3.0.0, direnv 2.38.2, fnm 1.39.0 |

## Target machine

1. MacBook Air with Apple Silicon (arm64), on macOS 26 Tahoe (Homebrew installed its `arm64_tahoe` packages). Run `sw_vers` for the exact version.
2. zsh, the macOS default shell.
3. Homebrew in `/opt/homebrew`, and Apple's Command Line Tools (installed by the Homebrew installer).
4. Homebrew versions at the time of writing: kitty 0.51.1, neovim 0.12.7, yazi 26.9.1, llvm 23.1.7, tree-sitter-cli 0.27.2, fzf 0.75.0, starship 1.28.0.

## Files

| In this repo | On the Mac | What it is |
|---|---|---|
| `zshrc` | `~/.zshrc` | zsh: zinit plugins, vi mode, aliases, fzf, zoxide, starship, direnv, fnm |
| `gitconfig` | appended to `~/.gitconfig` | delta as the pager, diff3 conflict style, `main` as the default branch |
| `config/kitty/` | `~/.config/kitty/` | kitty and the frosted-silver theme |
| `config/starship/` | `~/.config/starship/` | prompt |
| `config/yazi/` | `~/.config/yazi/` | file manager (`ranger` is an alias for yazi) |
| `config/eza/` | `~/.config/eza/` | `ls` colours. `EZA_CONFIG_DIR` in zshrc points here |
| `config/btop/` | `~/.config/btop/` | system monitor and its theme |
| `config/nvim/` | `~/.config/nvim/` | Neovim |
| `clangd/config.yaml` | `~/Library/Preferences/clangd/config.yaml` | clangd user config. On macOS clangd reads it from this folder, not from `~/.config` |
| `bin/clangd-wrapper` | `~/.local/bin/clangd-wrapper` | nvim starts clangd through this script |
| `claude/settings.json`, `claude/statusline.sh` | `~/.claude/` | Claude Code settings and status line |

## Setup

Do the steps in order, because each one needs the steps before it. Paste one command at a time, press Enter once, and wait for the prompt to come back before the next command. Steps 1 to 5 run in macOS's Terminal app. From step 6 on, use kitty.

### 1. Install Homebrew

1. Press Cmd+Space, type `Terminal`, press Enter.
2. Run:
   ```
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
   When it asks for `Password:`, type your Mac login password (nothing shows while you type) and press Enter. When it prints `Press RETURN/ENTER to continue`, press Enter. If a popup asks to install the command line developer tools, click Install. Wait for `Installation successful!`.
3. Run (prints nothing):
   ```
   echo >> ~/.zprofile
   ```
4. Run (prints nothing):
   ```
   echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
   ```
5. Run (prints nothing):
   ```
   eval "$(/opt/homebrew/bin/brew shellenv)"
   ```
6. Run. It prints `Homebrew` and a version number:
   ```
   brew --version
   ```

### 2. Download this repo

Run:
```
git clone https://github.com/fadli0029/mac-setup.git ~/mac-setup
```

HTTPS needs nothing set up. An SSH URL (`git@github.com:...`) needs an SSH key added to a GitHub account, even for a public repo ([GitHub docs](https://docs.github.com/en/get-started/git-basics/about-remote-repositories)). Once your work GitHub SSH key is set up on the Mac, you can switch this repo to SSH:

1. Check that the key works. The first time, it asks `Are you sure you want to continue connecting`; check that the fingerprint it shows is on [GitHub's list](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints), then type `yes` and press Enter. It prints `Hi <your work GitHub username>! You've successfully authenticated`:
   ```
   ssh -T git@github.com
   ```
2. Switch the repo's URL (prints nothing):
   ```
   git -C ~/mac-setup remote set-url origin git@github.com:fadli0029/mac-setup.git
   ```
3. Check. Both lines show the `git@github.com:` URL:
   ```
   git -C ~/mac-setup remote -v
   ```

### 3. Install the tools

1. Run:
   ```
   brew update
   ```
2. kitty and the font:
   ```
   brew install --cask kitty font-maple-mono-nf-cn
   ```
3. yazi and its preview tools, as listed in [yazi's install guide](https://yazi-rs.github.io/docs/installation). This takes a while:
   ```
   brew install yazi ffmpeg-full sevenzip jq poppler fd ripgrep fzf zoxide resvg imagemagick-full font-symbols-only-nerd-font
   ```
4. Link the two full versions, as yazi's guide says:
   ```
   brew link ffmpeg-full imagemagick-full -f --overwrite
   ```
5. Everything else. llvm is large, so this also takes a while:
   ```
   brew install neovim tree-sitter-cli starship bat glow eza direnv fnm git-delta lazygit btop gh llvm ruff uv universal-ctags
   ```
6. Check. It should print only `all good`:
   ```
   for c in nvim yazi starship eza bat glow fzf fd rg zoxide direnv fnm delta lazygit btop jq tree-sitter ruff uv ctags; do command -v $c >/dev/null || echo "missing: $c"; done; ls -d /Applications/kitty.app >/dev/null && echo "all good"
   ```

The Homebrew kitty package installs the same official build as kitty's own installer (the `.dmg` from kitty's GitHub releases) into `/Applications`, and also puts the `kitty` and `kitten` commands on your PATH.

### 4. Make Caps Lock act as Escape

The Linux PC maps Caps Lock to Escape.

1. Open System Settings and click Keyboard in the sidebar.
2. Click Keyboard Shortcuts, then Modifier Keys in the list on the left.
3. Set the Caps Lock pop-up menu to Escape, then click Done.

### 5. Put the config files in place

Each command prints nothing.

1. Keep a copy of any existing `~/.zshrc`:
   ```
   [ -e ~/.zshrc ] && mv ~/.zshrc ~/.zshrc.before-mac-setup
   ```
2. ```
   cp ~/mac-setup/zshrc ~/.zshrc
   ```
3. ```
   mkdir -p ~/.config && cp -R ~/mac-setup/config/. ~/.config/
   ```
4. ```
   cat ~/mac-setup/gitconfig >> ~/.gitconfig
   ```
5. ```
   mkdir -p ~/Library/Preferences/clangd && cp ~/mac-setup/clangd/config.yaml ~/Library/Preferences/clangd/
   ```
6. ```
   mkdir -p ~/.local/bin && cp ~/mac-setup/bin/clangd-wrapper ~/.local/bin/
   ```
7. Homebrew keeps its llvm off PATH, because macOS already has clang. Link only clangd and clang-format, the two tools nvim needs, so `clang` and `clang++` stay Apple's. First clangd:
   ```
   ln -sf /opt/homebrew/opt/llvm/bin/clangd ~/.local/bin/clangd
   ```
8. ```
   ln -sf /opt/homebrew/opt/llvm/bin/clang-format ~/.local/bin/clang-format
   ```

### 6. Open kitty and check the shell

1. Press Cmd+Space, type `kitty`, press Enter. The first time, macOS may ask whether to open an app downloaded from the internet; click Open.
2. On first start, zsh downloads zinit and its plugins. Wait for the prompt.
3. `ls` should show icons and colours.
4. Press Esc. The cursor turns into a block (vi command mode). Press `i` to go back to typing.
5. Press Ctrl+T. fzf opens with a file preview. Press Esc to close it.
6. Run. It prints `ok`, or an error naming a missing function. The vi text objects (`ci(`, `da"`) and the `sa`/`sd`/`sr` keys need these zsh functions:
   ```
   autoload -Uz +X select-bracketed select-quoted surround && echo ok
   ```
7. Run. It prints `hi`:
   ```
   echo hi | cat
   ```

If the text does not look like Maple Mono, open the font picker with `kitten choose-fonts` and compare the family name with `font_family` in `~/.config/kitty/kitty.conf`.

### 7. Install Node and the language servers

1. Install the current LTS Node. As the first version fnm installs, it becomes the default:
   ```
   fnm install --lts
   ```
2. Restart the shell so Node is on PATH:
   ```
   exec zsh
   ```
3. Run. It prints a version:
   ```
   node --version
   ```
4. Install the language servers into `~/.local`. A plain `npm i -g` puts them inside the active Node version, and fnm switches versions in any folder with a `.nvmrc`, which would hide them:
   ```
   npm i -g --prefix ~/.local vim-language-server pyright
   ```
5. Run. It prints two paths under `~/.local/bin`:
   ```
   command -v vim-language-server pyright-langserver
   ```

nvim uses vim-language-server for Vim script. Claude Code's pyright-lsp plugin (step 11) uses pyright.

### 8. Install pynvim

nvim's Python provider is pinned to `/usr/bin/python3` (`config/nvim/lua/globals.lua`), and wilder.nvim's `:` command-line completion needs pynvim there. Do this before step 9, because wilder registers its Python functions when it is installed.

1. Warnings that a folder is not on PATH, or that a newer pip exists, are fine:
   ```
   /usr/bin/python3 -m pip install --user pynvim
   ```
2. Run. It prints `ok`:
   ```
   /usr/bin/python3 -c "import pynvim; print('ok')"
   ```

### 9. Open nvim for the first time

1. Run `nvim`. lazy.nvim downloads about 80 plugins and nvim-treesitter compiles its parsers. Wait until the Lazy window shows everything finished, press `q`, then type `:qa` and press Enter.
2. Run `nvim` again. It should open with no red error messages.
3. Optional: run `:checkhealth` inside nvim to list anything missing.

If the `:` completion popup is missing or nvim says `Wilder.nvim missing`, run `:UpdateRemotePlugins`, then quit and open nvim again.

If the Lazy window reports a failed build for LeaderF, LeaderF still works. The build only adds an optional C extension that makes it faster.

### 10. Set your work git name and email

`user.name` is your real full name as it should appear on commits, not a GitHub username. `user.email` is your work email; GitHub links commits to your work account through it.
```
git config --global user.name "Your Name"
```
```
git config --global user.email "you@yourcompany.com"
```

### 11. Install Claude Code and its settings

1. Install with the [official installer](https://code.claude.com/docs/en/setup):
   ```
   curl -fsSL https://claude.ai/install.sh | bash
   ```
2. ```
   mkdir -p ~/.claude
   ```
3. Copy the status line script (prints nothing):
   ```
   cp ~/mac-setup/claude/statusline.sh ~/.claude/
   ```
4. Claude Code may already have created `~/.claude/settings.json` (for example with `theme` and `modelSettings`). Create an empty one only if it does not exist (prints nothing):
   ```
   [ -e ~/.claude/settings.json ] || echo '{}' > ~/.claude/settings.json
   ```
5. Merge this repo's settings into it (prints nothing). Settings already in the file stay. If both set the same key, the value from this repo wins:
   ```
   jq -s '.[0] * .[1]' ~/.claude/settings.json ~/mac-setup/claude/settings.json > ~/.claude/settings.json.new && mv ~/.claude/settings.json.new ~/.claude/settings.json
   ```
6. Run. It prints `merged`:
   ```
   jq -e '.statusLine and .enabledPlugins' ~/.claude/settings.json >/dev/null && echo merged
   ```
7. Run `claude` and log in with your company account, if you have not already.
8. In Claude Code, run these two commands. If one says the plugin is already installed, the merged `enabledPlugins` setting installed it; nothing more to do:
   ```
   /plugin install clangd-lsp@claude-plugins-official
   ```
   ```
   /plugin install pyright-lsp@claude-plugins-official
   ```

`settings.json` sets: Opus with 1M context, medium effort, thinking always on, the status line, the clangd and pyright plugins, vim keys in the prompt, auto-compact at 1M tokens, no compaction while idle, no away summary, push notifications on, the auto-mode and workflow warnings skipped, and chat history kept for 100000 days. Settings the company manages centrally override these.

### 12. Company C++ style (open item)

Two things in `config/nvim` still follow the PC's personal C++ style. Change them on the Mac to the company's convention, and do not commit that change to this repo.

1. `<space>f` in C and C++ files (`lua/config/lsp.lua`, the clang-format block) uses the project's `.clang-format` when it finds one. Otherwise it points at `~/Scripts/.clang-format`, which does not exist on the Mac, so clang-format exits with an error.
2. `after/ftplugin/c.vim` and `after/ftplugin/cpp.vim` set a 2-space, Google-style indent (`tabstop`, `shiftwidth`, `cinoptions`).

## Checks to run on the Mac

These could not be tested from the Linux PC.

1. clangd finds the macOS SDK headers when a file has no `compile_commands.json`. Run both commands; the last line should report 0 errors:
   ```
   printf '#include <iostream>\nint main() {}\n' > /tmp/t.cpp
   ```
   ```
   clangd --check=/tmp/t.cpp 2>&1 | tail -3
   ```
2. Company code is built on Linux servers. clangd on the Mac indexes it properly only with a `compile_commands.json` whose paths exist on the Mac. Linux-only headers will show as errors.
3. kitty sends Alt for both Option keys (`macos_option_as_alt yes`). On a non-US keyboard layout this blocks characters typed with Option.
4. macOS takes Ctrl+Up (Mission Control) and F11 (volume). In nvim these keys resume yazi and toggle spell check. Neither key is used on the Mac, and the config leaves them unchanged.

## What changed from the Linux configs

1. `zshrc`
   - Removed: the systemd ssh-agent socket, CUDA, a PaddleOCR variable, PATH entries for grok, opencode, Go, npm-global and personal scripts, an xv6 gdb alias, a project scaffolding PATH entry, secrets, the `sizeof` and `cxx` wrappers (their scripts are not on the Mac), the `sudo` y/N wrapper, and a window-title hook used by the Hyprland bar.
   - Changed: fzf loads with `source <(fzf --zsh)`, because Arch's `/usr/share/fzf` files do not exist on macOS. `EZA_CONFIG_DIR` is set, because eza on macOS reads `~/Library/Application Support/eza` by default.
   - Fixed, on the PC as well: `cat` hands stdin, flags and redirected output to the real `cat`; the ssh background tint prints only when stdout is a terminal, so piped ssh output stays clean.
2. `config/kitty/kitty.conf`: removed `hide_window_decorations`, which hid the title bar under Hyprland. Added `macos_option_as_alt yes` for nvim's Alt mappings, and `background_blur 32`, because Hyprland blurred the theme's 0.5 opacity background on the PC while macOS kitty blurs it itself.
3. `config/yazi`: files open with `open` instead of `xdg-open`. The PDF opener (zathura, a browser) is removed, so PDFs open in the macOS default app. `y` and `Y` copy paths with yazi's built-in `copy path`, because the old `echo -n ... | wl-copy` prints `-n` under macOS `/bin/sh`. Executables are coloured by permission bit (`is = "exec"`), because macOS binaries are Mach-O, not ELF.
4. `config/btop/btop.conf`: only the four changed settings (theme, transparent background, vim keys, sort by memory). The Linux file also had an NVIDIA GPU panel. btop writes the rest of its defaults into the file when it exits.
5. `gitconfig`: only the delta, diff, merge and init settings. No identity, and no global hooks or global gitignore.
6. `config/nvim`
   - Removed the upstream author's header in `init.lua`, the author line in the Python header snippet, and the upstream spell word list. The upstream README, GUIDE and docs folder were not copied.
   - Removed aside.nvim and its two dependencies, which download from a personal GitHub account.
   - Removed overseer.nvim and the C++ build menu (`,b` keys), F9 compile-and-run in C++ files, and `,dp` (nvim-gdb), because builds run on the servers.
   - Removed plugins that switch on only on macOS (markdown-preview, vim-grammarous, firenvim), so nvim behaves as on the PC, and OS-gated plugins that never run on macOS (nvim-gdb, vim-oscyank, neuims, vim-xkbswitch). The statusline's input-method indicator, which errored on macOS without xkbswitch, now shows nothing, as on the PC.
   - LeaderF icons are off and the window title shows the hostname on every OS, as on the PC.
   - `:JSONFormat` and F9 in Python files call `python3`, because macOS has no `python`.
   - clangd no longer gets `-std=c++2c` as its fallback flag, because that flag broke C files.
7. `claude/statusline.sh`: the `~` replacement is rewritten for macOS's bash 3.2.
8. `claude/settings.json`: keeps only the settings listed in step 11. Personal rules, hooks, plugins and skills are left out.

## What was left out

1. Linux desktop configs: Hyprland, the bar, rofi, mako, zathura.
2. Personal scripts, secrets, shell history, personal Claude Code rules, hooks and skills, the git-shield hooks and the global gitignore.

## Updating

1. Note the current version, then pull:
   ```
   cd ~/mac-setup && old=$(git rev-parse HEAD) && git pull
   ```
2. List the files that changed. It prints nothing if there were no changes:
   ```
   git diff --stat $old HEAD
   ```
3. Copy only those files to their place on the Mac (see Files). Your Mac-only edits live in the copies, so check each one with `diff` before you overwrite it.
