# dotfiles

My shell, editor and tool configuration, for macOS (Apple Silicon and Intel) and
Debian/Ubuntu Linux. [mise](https://mise.jdx.dev) does the work: it installs
system packages and developer tools, symlinks these files into place, and
installs the Vim, Neovim and tmux plugins.

## Setup

Install mise, clone this repo, and link mise's config from it:

```bash
git clone git@github.com:pragmatic/dotfiles.git ~/Code/pragmatic/dotfiles
mkdir -p ~/.config/mise
ln -s ~/Code/pragmatic/dotfiles/.config/mise/*.toml ~/.config/mise/
mise bootstrap --dry-run   # preview
mise bootstrap
```

`mise bootstrap` then:

1. Installs system packages: Homebrew formulae and casks on macOS, apt
   packages on Linux.
2. Clones this repo and [tpm](https://github.com/tmux-plugins/tpm), the tmux
   plugin manager.
3. Symlinks every file listed under `[dotfiles]` in `.config/mise/config.toml`
   into `$HOME`.
4. Installs the tools under `[tools]`: languages, cloud CLIs, Kubernetes and
   Git tools, Neovim and others.
5. Runs the `bootstrap` task, which installs the Vim, Neovim and tmux plugins
   headlessly. Run it again any time with `mise run bootstrap`.

To add a dotfile, put it in this repo and add a line for it under `[dotfiles]`.

### Machine-specific settings

These files are read if they exist, but they stay out of the repo:

| File | For |
|---|---|
| `~/.bash_local` | PATH entries and exports for this machine only |
| `~/.gitconfig.local` | Git settings such as a per-directory identity; included last, so it wins |
| `~/.config/mise/config.local.toml` | Tools and environment for this machine only |

## What's here

| Path | What it configures |
|---|---|
| `.bash_profile`, `.bashrc` | Bash: environment, prompt, history, aliases, completion |
| `.inputrc`, `.lesskey` | Readline history search; colours in `less` and man pages |
| `.config/mise/` | Packages, tools, dotfiles and environment, per OS and CPU |
| `.gitconfig`, `.gitignore`, `.gitattributes` | Git defaults, global ignores, decrypted diffs |
| `.tigrc`, `.config/lazygit/` | Terminal Git UIs |
| `.tmux.conf` | tmux |
| `.vimrc`, `.vim/` | Vim, its colorscheme, and vim-plug |
| `.config/nvim/` | Neovim, on NvChad, set up to match Vim |
| `.terraformrc`, `.tofurc` | Shared provider plugin cache for Terraform and OpenTofu |
| `.granted/config` | [Granted](https://granted.dev), for assuming AWS roles |
| `macos-defaults.sh` | macOS system preferences (run by hand) |

### Shell

Bash on both platforms. `.bash_profile` holds what child processes inherit:
the Homebrew prefix for the Mac's architecture, PATH, and exported variables.
`.bashrc` holds per-shell setup. Each file's header explains the split.

- **Prompt:** [powerline-go](https://github.com/justjanne/powerline-go) shows
  the host over SSH, the AWS profile, directory, Git status, exit code and
  command duration. While [kubie](https://github.com/sbstp/kubie) is active,
  it also shows the Kubernetes context. Its colours change with the day of the
  week.
- **History:** unlimited, timestamped, with duplicates and common commands left
  out, and searched with [hstr](https://github.com/dvorka/hstr).
- **Navigation:** [zoxide](https://github.com/ajeetdsouza/zoxide) for
  frequently used directories, and `cdr` to jump to a repo's root.
- **AWS:** `assume` (Granted) and `awsume`/`ap` are sourced, so they can set
  credentials in the current shell. Profile names tab-complete.
- **Helpers:** `genpasswd [length] [charset]` for random passwords, and
  `brewoutdated` for outdated Homebrew casks.

mise is activated in interactive shells. Login shells that aren't interactive,
such as scripts and `bash -lc`, use mise's shims instead.

### mise

`.config/mise/config.toml` is shared by every machine. mise adds files for the
platform it runs on:

- `config.macos.toml`: Homebrew packages and casks, GNU coreutils/sed/make
  ahead of the BSD versions on PATH, and Docker's commands without its bundled
  `kubectl`.
- `config.macos-arm64.toml`, `config.macos-x64.toml`: the Homebrew prefix.
- `config.linux.toml`: apt packages.

### Git

`.gitconfig` uses SSH for GitHub URLs, histogram diffs, `vimdiff`, branches
sorted by most recent commit, and pushes that set the upstream on first push.
`.gitattributes` decrypts SOPS `secrets.yaml` files and Ansible Vault files for
`git diff`. For browsing history, there's [tig](https://jonas.github.io/tig/)
with a Neonwolf colour scheme, and
[lazygit](https://github.com/jesseduffield/lazygit).

### tmux

- **Prefix:** `C-a`, with screen-style keys for new windows and detaching.
- **Splits and layouts:** `|` and `_` split in the current directory, and
  `M-1`…`M-5` pick a layout.
- **Status bar:** shows the pane's title when a program sets one. Its colour is
  set per host, so you can tell machines apart.
- **Moving around:** `C-h/j/k/l` move between tmux panes and Vim/Neovim windows
  alike, through vim-tmux-navigator.
- **Clipboard:** tmux passes OSC 52 through to the terminal, so a yank in Vim
  or Neovim reaches the system clipboard, even over SSH.
- **Sessions:** tmux-resurrect and tmux-continuum save sessions and restore
  them.

### Vim

Vim is `EDITOR`, and Git's editor. `.vimrc` uses vim-plug and sets up
vim-airline, ALE, fugitive, vim-go, YouCompleteMe, NERDTree and Tagbar, with
Terraform and Ansible support. Some keys:

| Key | Does |
|---|---|
| `F3` | Toggle line numbers and signs |
| `F6` | Strip trailing whitespace |
| `F8` | Toggle Tagbar |
| `<leader>n`, `<leader>t` | Focus or toggle NERDTree |
| `C-a z` | Zoom the current window, or restore the layout |

`.vim/colors/inatick.vim` is the colorscheme for Vim and Neovim alike.

### Neovim

`.config/nvim/` is built on [NvChad](https://nvchad.com) (v2.5, with lazy.nvim),
and set up to look and behave like the Vim setup:

- **Same plugins and keys:** the Vim plugins are ported, and NvChad's built-ins
  replace a few: nvim-tree for NERDTree, its statusline for airline, nvim-cmp
  with LSP for YouCompleteMe, and conform for format-on-save. The keys from the
  table above do the same things. `F4` toggles the tabline, which starts hidden.
- **Same colours:** `lua/inatick/` applies Vim's inatick colours over NvChad's
  base46 themes. `scripts/inatick-from-vim.py` generates `lua/inatick/groups.lua`
  from what terminal Vim shows. The statusline and tabline use vim-airline's
  powerlineish colours. `lua/themes/inatick.lua` gives base46 a palette taken
  from inatick, so NvChad's own windows match too: Telescope, nvim-tree,
  completion, Mason and Lazy.

After changing `lua/themes/inatick.lua`, rebuild base46's cache with
`:lua require("base46").load_all_highlights()`.

### macOS defaults

`macos-defaults.sh` sets system preferences with `defaults write`: keyboard
repeat, trackpad, Finder, screenshots, the menu bar clock and more. It's based
on [mathiasbynens/dotfiles](https://mths.be/macos). It asks for `sudo` and
isn't part of `mise bootstrap`, so run it by hand on a new Mac:

```bash
./macos-defaults.sh
```

## License

[MIT](LICENSE)
