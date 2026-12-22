# dotfiles-ubuntu

My terminal setup for Ubuntu, managed with [chezmoi](https://www.chezmoi.io/). One command on a
fresh machine installs the tools, writes the config files, downloads the font and plugins, and
loads the GNOME Terminal colour profile.

- [What you get](#what-you-get)
- [Requirements](#requirements)
- [Install on a new machine](#install-on-a-new-machine)
- [What the install does, step by step](#what-the-install-does-step-by-step)
- [After installing](#after-installing)
- [Day-to-day use](#day-to-day-use)
- [Repository layout](#repository-layout)
- [Using this as a starting point for your own setup](#using-this-as-a-starting-point-for-your-own-setup)
- [Troubleshooting](#troubleshooting)
- [Uninstalling](#uninstalling)
- [License](#license)

## What you get

| Area | What | Where it comes from |
|---|---|---|
| Shell | **zsh** as the login shell, with [Oh My Zsh](https://ohmyz.sh/) and the `git`, `sudo` (press <kbd>Esc</kbd> twice to prefix `sudo`), `extract`, [`zsh-autosuggestions`](https://github.com/zsh-users/zsh-autosuggestions) and [`zsh-syntax-highlighting`](https://github.com/zsh-users/zsh-syntax-highlighting) plugins | `dot_zshrc`, `.chezmoiexternal.toml` |
| Prompt | [starship](https://starship.rs/) with its default config (git branch and status, language versions, command duration) | `dot_zshrc` |
| History | 100,000 entries, shared between open terminals, duplicates removed | `dot_zshrc` |
| `ls` | [eza](https://eza.rocks/) with icons, directories first. `ll` = long list with git status, `lt` = 2-level tree | `dot_zshrc` |
| `cat` | [bat](https://github.com/sharkdp/bat) with syntax highlighting (no pager) | `dot_zshrc` |
| `cd` | [zoxide](https://github.com/ajeetdsouza/zoxide): `z proj` jumps to the most-used directory matching "proj" | `dot_zshrc` |
| Fuzzy finding | [fzf](https://github.com/junegunn/fzf): <kbd>Ctrl</kbd>+<kbd>R</kbd> history search, <kbd>Ctrl</kbd>+<kbd>T</kbd> file picker with a bat preview, <kbd>Alt</kbd>+<kbd>C</kbd> cd into a directory | `dot_zshrc` |
| Search | [ripgrep](https://github.com/BurntSushi/ripgrep) (`rg`) and [fd](https://github.com/sharkdp/fd) (`fd`) | install script |
| Per-project env | [direnv](https://direnv.net/): loads `.envrc` when you enter a directory | `dot_zshrc` |
| Git | [delta](https://github.com/dandavison/delta) as the pager for `git diff`, `git log -p`, `git show` and `git add -p`; <kbd>n</kbd>/<kbd>N</kbd> jump between files | `dot_gitconfig.tmpl` |
| Font | [JetBrains Mono Nerd Font](https://www.nerdfonts.com/), which provides the icons used by eza and starship | `.chezmoiexternal.toml` |
| Terminal | GNOME Terminal profile "Ghostty" (dark `#282C34` background, Tomorrow Night palette), set as the default profile | `gnome-terminal/profiles.dconf` |
| Claude Code | [Claude Code](https://code.claude.com/) installed, with its settings and a coloured status line: model, folder, git branch, uncommitted changes, ahead/behind, context usage | `dot_claude/` |
| Also installed | `tmux`, `jq` | install script |

Your git name and email are **not** stored in this repository. chezmoi asks for them the first
time it runs on a machine.

## Requirements

- **Ubuntu 24.04 or newer** (tested on 26.04). Other Debian-based systems will probably work.
  On Ubuntu 22.04 `eza` and `git-delta` are not in apt: the install script tells you which
  packages it could not install.
- A user that can run `sudo`. You will be asked for your password once.
- `curl` and `git`. On a fresh Ubuntu install, run:

  ```sh
  sudo apt update && sudo apt install -y curl git
  ```

- Internet access to github.com, the Ubuntu mirrors, starship.rs (only if starship is not in
  apt) and claude.ai.

## Install on a new machine

### Option A: one command

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply skmuiruri/dotfiles-ubuntu
```

This installs chezmoi into `~/.local/bin`, clones this repository into `~/.local/share/chezmoi`,
and applies it. It will:

1. Ask for your **git user name** and **git email address**.
2. Ask for your **sudo password** to install packages and change your login shell.
3. Install everything and write the config files.

Then **log out and log back in** (or reboot) so zsh becomes your login shell, and open a new
GNOME Terminal window.

### Option B: step by step (review before anything changes)

Use this on a machine that already has its own `~/.zshrc` or `~/.gitconfig`, so you can see
what will be replaced.

1. Install chezmoi:

   ```sh
   sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin
   export PATH="$HOME/.local/bin:$PATH"
   ```

2. Clone the repository without applying it (you will be asked for your git name and email):

   ```sh
   chezmoi init skmuiruri/dotfiles-ubuntu
   ```

3. See what would change in your home directory:

   ```sh
   chezmoi diff
   ```

   Back up anything you want to keep, for example `cp ~/.zshrc ~/.zshrc.bak`.

4. Apply:

   ```sh
   chezmoi apply -v
   ```

5. Log out and back in, then open a new terminal.

### Skipping the prompts

To install without being asked for your name and email (for example from a script), pass the
answers on the command line:

```sh
chezmoi init --apply skmuiruri/dotfiles-ubuntu \
  --promptString "Git user name=Your Name" \
  --promptString "Git email address=you@example.com"
```

## What the install does, step by step

chezmoi runs things in this order:

1. **Writes its config** (`~/.config/chezmoi/chezmoi.toml`) from `.chezmoi.toml.tmpl`: your git
   name and email, and `umask = 0o022` so files are created `644` and folders `755`.
2. **Runs `run_once_before_10-install-packages.sh`** (once per machine):
   - `apt install` zsh, git, curl, jq, eza, bat, fzf, zoxide, git-delta, ripgrep, fd-find,
     direnv, tmux, fontconfig, dconf-cli
   - installs starship from apt, or from the official installer into `~/.local/bin` if apt
     does not have it
   - installs Claude Code using the official installer if it is not already installed
   - makes zsh your login shell with `chsh`
3. **Writes the dotfiles**: `~/.zshrc`, `~/.gitconfig`, `~/.claude/settings.json`,
   `~/.claude/statusline.sh`.
4. **Fetches the externals** listed in `.chezmoiexternal.toml`:
   - clones Oh My Zsh into `~/.oh-my-zsh`
   - clones zsh-autosuggestions and zsh-syntax-highlighting into `~/.oh-my-zsh/custom/plugins/`
   - downloads the latest JetBrains Mono Nerd Font release into
     `~/.local/share/fonts/JetBrainsMonoNerd/`

   The git clones are refreshed with `git pull` when you run `chezmoi apply` and more than a
   week has passed. The font is refreshed after 30 days.
5. **Runs `run_onchange_after_20-font-cache.sh`**: rebuilds the font cache (`fc-cache`) so the
   new font can be used immediately.
6. **Runs `run_onchange_after_30-gnome-terminal.sh`**: loads `gnome-terminal/profiles.dconf`
   into dconf, which creates the colour profile and makes it the default. It is skipped when
   there is no desktop session, for example over SSH. Run `chezmoi apply` again from a desktop
   terminal to load it.

`run_once_` scripts run once per machine. `run_onchange_` scripts run again whenever their
content (or the file they embed) changes.

## After installing

Check that everything works in a new terminal window:

```sh
echo $SHELL          # /usr/bin/zsh
ls                   # coloured, with file icons
ll                   # long list with a git column
z ~                  # zoxide works
git -C ~/.local/share/chezmoi log -p -1   # diff shown through delta
claude               # Claude Code, with the status line at the bottom
```

If icons show up as empty boxes or question marks, see
[Troubleshooting](#icons-show-as-boxes-or-question-marks).

Things that are **not** included, so install them yourself if you need them: language
runtimes (Node.js, Python tools, Java), editors and IDEs, SSH keys, and any secrets.
`~/.zshrc` adds `~/.local/node-v24.18.0-linux-x64/bin` and the JetBrains Toolbox scripts
folder to `PATH`; those lines do nothing if the folders do not exist.

## Day-to-day use

chezmoi keeps a **source copy** of each file in `~/.local/share/chezmoi` (this repository) and
writes it to your home directory when you run `chezmoi apply`.

| Task | Command |
|---|---|
| Edit a managed file | `chezmoi edit ~/.zshrc` then `chezmoi apply`. Or edit `~/.zshrc` directly and run `chezmoi re-add ~/.zshrc` |
| See what would change | `chezmoi diff` |
| Apply changes | `chezmoi apply -v` |
| Start managing a new file | `chezmoi add ~/.config/something/config.toml` |
| Go to the repository | `chezmoi cd` (type `exit` to return) |
| Save and publish changes | `chezmoi cd`, then `git add -A && git commit -m "..." && git push` |
| Get changes made on another machine | `chezmoi update` (= `git pull` + `chezmoi apply`) |
| Check for problems | `chezmoi doctor` |

### Saving GNOME Terminal changes

GNOME Terminal stores its settings in dconf, not in a file. After changing colours, fonts or
profiles in the Preferences window, save them into the repository:

```sh
dconf dump /org/gnome/terminal/ > "$(chezmoi source-path)/gnome-terminal/profiles.dconf"
chezmoi cd
git commit -am "Update GNOME Terminal profile" && git push
```

Other machines pick up the change with `chezmoi update`.

### Secrets

Never commit API keys or tokens: **this repository is public**. Put them in a file that
chezmoi does not manage, such as `~/.secrets`:

```sh
# ~/.secrets  (chmod 600)
export SOME_API_KEY=...
```

and load it at the end of `~/.zshrc`:

```sh
[ -f ~/.secrets ] && source ~/.secrets
```

## Repository layout

chezmoi uses file name prefixes to decide where and how each file is written: `dot_` becomes
`.`, `private_` means "not readable by other users", and `.tmpl` means the file is a
[template](https://www.chezmoi.io/user-guide/templating/).

```
.
├── .chezmoi.toml.tmpl                     chezmoi config: asks for git name/email, sets umask
├── .chezmoiexternal.toml                  Oh My Zsh, zsh plugins and the Nerd Font, fetched from upstream
├── .chezmoiignore                         files in this repo that are NOT copied to $HOME
├── LICENSE                                MIT license (ignored by chezmoi)
├── README.md                              this file (ignored by chezmoi)
├── dot_zshrc                              -> ~/.zshrc
├── dot_gitconfig.tmpl                     -> ~/.gitconfig (name/email filled in per machine)
├── dot_claude/
│   ├── settings.json.tmpl                 -> ~/.claude/settings.json (home path filled in per machine)
│   └── statusline.sh                      -> ~/.claude/statusline.sh
├── gnome-terminal/profiles.dconf          GNOME Terminal profiles (dconf dump), loaded by the script below
├── private_dot_local/private_share/.keep  keeps ~/.local and ~/.local/share at mode 700
├── run_once_before_10-install-packages.sh       installs packages, Claude Code, sets zsh as login shell
├── run_onchange_after_20-font-cache.sh.tmpl     rebuilds the font cache when fonts change
└── run_onchange_after_30-gnome-terminal.sh.tmpl loads the GNOME Terminal profile when it changes
```

## Using this as a starting point for your own setup

1. Fork this repository on GitHub, or copy its files into a new repository of your own.
2. Install with your fork's name: `chezmoi init --apply <your-github-user>/<repo-name>`.
3. Edit what you want to be different:
   - `dot_claude/settings.json.tmpl` has my Claude Code preferences, including
     `"skipDangerousModePermissionPrompt": true` (no confirmation when starting in bypass
     permissions mode) and the Vercel plugin. Remove anything you don't want.
   - `gnome-terminal/profiles.dconf`: replace it with your own `dconf dump /org/gnome/terminal/`.
   - `run_once_before_10-install-packages.sh`: add or remove packages. Remove the Claude Code
     block if you don't use it.

## Troubleshooting

### Icons show as boxes or question marks

The icons come from the Nerd Font. Check that it is installed:

```sh
fc-list | grep -c "JetBrainsMono Nerd"    # should be more than 0
```

If it is 0, run `chezmoi apply -v` and then `fc-cache -f`. If the font is installed but icons
still don't show, select it explicitly: GNOME Terminal → Preferences → your profile → Text →
untick *Use the system fixed width font* → choose **JetBrainsMono Nerd Font Mono**.

### The shell is still bash

`chsh` only takes effect at the next login. Log out and back in. To check:
`getent passwd "$USER" | cut -d: -f7` should print `/usr/bin/zsh`.

### The GNOME Terminal profile was not applied

The script skips it when there is no desktop session (you will see
`chezmoi: no desktop session, skipping GNOME Terminal profile`). Run this from a terminal on the
desktop:

```sh
chezmoi state delete-bucket --bucket=entryState   # forget which run_onchange scripts already ran
chezmoi apply -v
```

### The install script failed partway through

`run_once_` scripts are recorded as done only when they succeed, so fix the cause (network,
apt lock, wrong sudo password) and run `chezmoi apply -v` again.

### `starship: command not found` or `eza: command not found`

Your Ubuntu release may not have the package in apt. The install script prints which packages
it could not install. Install those from the project's website, then open a new terminal.
`.zshrc` only enables each tool if it is installed, so the shell still works without it.

### chezmoi asks whether to overwrite a file

That file in your home directory is different from the version in this repository. Choose
*diff* to see the difference, or *overwrite* to take the repository version. Run
`chezmoi re-add <file>` instead if you want to keep your local version and save it to the
repository.

## Uninstalling

```sh
chezmoi purge          # removes chezmoi's config, state and the source copy of this repo
```

This leaves your dotfiles, Oh My Zsh, the font and the installed packages in place. Delete
them by hand if you no longer want them, and run `chsh -s /bin/bash` to switch back to bash.

## License

[MIT](LICENSE). Oh My Zsh, the zsh plugins, the Nerd Font and the installed tools are not part of
this repository: they are downloaded from their own projects and keep their own licenses.
