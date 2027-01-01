# Dotfiles

The `nvim`, `tmux` and `zsh` directories are GNU Stow packages. Run Stow
from the repository root with `--target="$HOME"`.

Install Git and GNU Stow first. Use a Nerd Font in your terminal for the
icons. On WSL, set the font in your terminal application.

Run the `--simulate` command first. If it reports conflicts, compare
the existing files with the package and back them up outside the repository
before running the install command. The `--ignore` options skip local logs
and downloaded plugins that may be present in an existing checkout.

## Neovim

Use Neovim 0.12 or newer. The configuration uses its built-in syntax tree
text objects. Install the following tools before the first launch.

- **Tree-sitter** needs the `tree-sitter` CLI (0.26.1 or newer), a C compiler,
  `curl` and `tar`. Check the CLI with `tree-sitter --version`.
- **Mason** also uses `unzip` and `gzip`. Install Node.js and npm for Pyright.
- **Telescope** uses `ripgrep` (`rg`) for live grep. Install `lazygit` if you
  use the `Ctrl+g` shortcut.

```sh
mkdir -p "$HOME/.config"
stow --simulate --verbose --ignore='nvim\.log' --target="$HOME" nvim
stow --ignore='nvim\.log' --target="$HOME" nvim
nvim
```

### First launch

1. **Plugins.** Neovim clones [lazy.nvim](https://lazy.folke.io/usage)
   and installs missing plugins automatically. Wait for installation to
   finish. Open `:Lazy` (`Space l`) to check for errors. Run `:Lazy install`
   to retry missing plugins. On a machine with existing plugins, run
   [`:Lazy restore`](https://lazy.folke.io/usage/lockfile) to match the versions in
   [lazy-lock.json](nvim/.config/nvim/lazy-lock.json). Use `:Lazy sync`
   only when you intend to update plugins and the lockfile.
2. **Parsers.** If `tree-sitter` is on `PATH`, Neovim installs the
   [configured parsers](nvim/.config/nvim/lua/plugins/nvim-treesitter.lua)
   in the background. Let the downloads and builds finish before quitting.
   If you installed the CLI later, restart Neovim. Use `:TSInstall python`
   to retry a single parser and `:TSUpdate` to update installed parsers.
3. **Language servers.** Open `:Mason` (`Space m a`) and install the
   servers you need. For Python, run `:MasonInstall pyright` and wait for
   completion. If a package is missing from the list, run `:MasonUpdate`
   to refresh the registry. For Scala, install a JDK and
   [Coursier](https://get-coursier.io/docs/cli-installation), open a Scala
   file to load `nvim-metals` and run `:MetalsInstall`.

Restart Neovim after setup. For Python, start it from a project with an
active `.venv`, open a Python file and run `:checkhealth vim.lsp` to verify
that Pyright is attached. Use `:checkhealth lazy mason nvim-treesitter`
to diagnose missing dependencies.

## tmux

Use a recent tmux (tested with 3.5a), Bash and `bc`. Install Python 3.8+
if you want to rebuild the tmux-which-key menu from YAML. Check for an
existing `~/.tmux.conf` first, as it takes precedence over the linked
`~/.config/tmux/tmux.conf`.

```sh
stow --simulate --verbose --no-folding --ignore='tmux/plugins' --target="$HOME" tmux
stow --no-folding --ignore='tmux/plugins' --target="$HOME" tmux
```

### Install plugins

Clone [Tmux Plugin Manager (TPM)](https://github.com/tmux-plugins/tpm)
once at the path used by [tmux.conf](tmux/.config/tmux/tmux.conf).

```sh
git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
```

Start a new server with `tmux`. If a server is already running, reload the
configuration from a shell inside tmux instead.

```sh
tmux source-file "$HOME/.config/tmux/tmux.conf"
```

Press **Ctrl+Space**, release both keys, then press **Shift+i** (capital
`I`). TPM installs and loads the declared plugins, including `tmux-sensible`,
`tmux-resurrect` and `tmux-which-key`. Wait for the completion message.

- **Ctrl+Space**, then **Space** opens the which-key menu.
- **Ctrl+Space**, then **Shift+u** (capital `U`) opens the plugin updater.

TPM detects the XDG configuration and installs plugins under
`~/.config/tmux/plugins/`. On a fresh install, `--no-folding` links the
individual configuration files so the downloaded plugins stay outside
the dotfiles repository.

## Zsh

Install Zsh and clone the missing dependencies into your home directory.
Skip each command if the corresponding directory is already installed.

```sh
git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
```

Preview the links before installing.

```sh
stow --simulate --verbose --target="$HOME" zsh
```

If Stow reports conflicts, compare the existing `~/.zshrc` and `~/.p10k.zsh`
with the files in `zsh/`. Move the conflicting files to a backup directory
outside the repository before continuing.

```sh
stow --target="$HOME" zsh
exec zsh
```

The package links `.zshrc`, `.p10k.zsh` and `.config/zsh/venv.zsh`.
Edit `zsh/.p10k.zsh` to adjust the Everforest
colors. Running `p10k configure` can overwrite those customizations.

### Python virtual environments

Interactive Zsh looks for the nearest `.venv` in the current directory or its
parents at startup, on directory changes and before each prompt. Creating an
environment with `uv sync` triggers the check at the next prompt. Poetry and
`python -m venv .venv` work with the same in-project layout.

When prompted, choose `y` to trust the project directory on this machine,
`o` to activate for this visit, or press Enter to skip until you leave.
Trust persists when you recreate `.venv` or replace a project at the same
path. Only trust directories whose contents you control. Activation puts
`.venv/bin` first on `PATH` and sets `VIRTUAL_ENV` without sourcing
`bin/activate`. Leaving the project removes the automatic activation.
Manually activated environments take precedence.

Use `venv-trusted` to list trusted directories and `venv-untrust` to revoke
trust for the current project, or `venv-untrust /path/to/project` for another
directory. Decisions are stored in
`${XDG_STATE_HOME:-$HOME/.local/state}/zsh/trusted-venvs`.
