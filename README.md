# Dotfiles

The `nvim`, `tmux` and `zsh` directories are GNU Stow packages. Run Stow
from the repository root with `--target="$HOME"`.

## Zsh

Install Zsh, Git and GNU Stow. Select a Nerd Font in your terminal for the
Powerlevel10k icons. On WSL, set the font in the Windows terminal application.

On a new machine, clone the missing dependencies into your home directory.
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
