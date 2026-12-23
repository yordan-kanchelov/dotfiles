# Dotfiles

Terminal setup for macOS, Debian/Ubuntu (incl. Linux Mint) and Omarchy, installed and kept in sync by one Ansible playbook.

For agent plugins, skills, and global prose instructions, start at [agent-setup/README.md](agent-setup/README.md). That bundle includes pinned Sloptrim setup for Claude, Codex, Hermes, and Pi. Stage and install it separately; the Ansible playbook does not deploy or link agent profiles.

## Features

- 🚀 **One-command setup** - `./bootstrap.sh` installs Ansible and runs the playbook
- 🛡️ **Safe installation** - Automatic backups before overwriting existing configs
- 🔁 **Idempotent** - Re-run any time; a second run reports `changed=0`
- 📦 **Modern CLI tools** - Curated collection of productivity-enhancing utilities
- 🎨 **Beautiful terminal** - Pre-configured with Nerd Fonts and modern themes
- ⚡ **Performance focused** - Fast shell startup: three plugins through sheldon, and the completion dump is rebuilt at most once a day
- 📝 **LazyVim IDE** - Full-featured Neovim setup with LSP, debugging, and more

## Quick Start

### Windows (native tools + Ubuntu/WSL by default)

Clone into your user folder, then run from Windows PowerShell or PowerShell 7:

```powershell
git clone https://github.com/yordan-kanchelov/dotfiles.git "$HOME\dotfiles"
cd "$HOME\dotfiles"
.\bootstrap.ps1 -WhatIf   # preview without installing or writing files
.\bootstrap.ps1
```

The Windows installer uses WinGet (Microsoft App Installer), installs the core tools in
`windows/packages.json`, and adds a managed block to PowerShell 7's current-user, all-hosts
profile. Existing profile content is preserved. Conflicting configs are backed up under
`~/.dotfiles_backup/windows-<timestamp>/`. Re-running keeps existing packages and unchanged configs.
After native configuration it runs `windows/setup-wsl.ps1` by default to install/configure
Ubuntu on WSL 2 and run the Linux playbook. It does **not** automatically reboot Windows.
If a restart is required, setup saves its options, prints a manual resume command and
registers a one-time continuation after your next Windows login; restart manually when ready.
Only `-RestartAndResume` opts into an immediate restart when needed. See the WSL section below
for account creation, UAC and restart details. Use `-SkipWsl` for native Windows only.
If script execution is disabled, invoke the trusted local script using
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bootstrap.ps1`; this applies only to that process.
The Dotfiles Terminal profile (and Yazi's PowerShell shell) uses process-only `RemoteSigned`,
so local profile scripts can load even when the Windows default is `Restricted`.
This does not change the machine or user execution policy; downloaded unsigned scripts remain restricted.
For other PowerShell launchers, use `pwsh -ExecutionPolicy RemoteSigned`, or explicitly choose
`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` if you want that policy for all your shells.

Open a new Windows Terminal tab using **Dotfiles PowerShell**. Select that profile as the default
in Terminal Settings if desired. Its per-user JSON fragment supplies Catppuccin Macchiato,
0xProto Nerd Font, 14pt text, block cursor, padding and 90% opacity. Fully restart Terminal
if the new fonts/profile do not appear immediately.

PowerShell includes vi editing, local history suggestions, Starship, zoxide (`z`), fnm,
`lg`, `vim`, `l`, `fvim` and the `y` directory-changing Yazi wrapper. PowerShell's existing
`ls` and `cat` commands are preserved. Starship reads the shared config directly; directory
junctions connect `%LOCALAPPDATA%\nvim` and `%APPDATA%\yazi\config` to the repository, without
requiring Developer Mode. Keep this checkout in place. Yazi Git-root navigation works on both
Windows and Unix; `!` opens PowerShell on Windows.

Node 22 is installed through fnm to match the Unix setup, but an existing default version is
preserved. Use `fnm use 22` or `fnm default 22` explicitly if wanted. Use `-SkipPackages`,
`-SkipNode`, `-SkipFonts`, `-SkipTerminal`, or `-SkipWsl` to omit individual steps. A native configs-only run is
`.\bootstrap.ps1 -SkipPackages -SkipNode -SkipWsl` (including font registration);
also add `-SkipFonts` to omit font installation. The 0xProto faces are downloaded from the
[Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) release on first run; faces that are already
installed are kept. Native path overrides do not sandbox WSL;
always use `-SkipWsl` when testing only native configuration.

WSL defaults are `-WslDistribution Ubuntu`,
`-WslRepository https://github.com/yordan-kanchelov/dotfiles.git` and `-WslRef main`.
These are forwarded as the launcher's `-Distribution`, `-Repository` and `-Ref` options;
`-IncludeOllama`, `-RestartAndResume` and `-WhatIf` are forwarded too. Ollama and immediate
restarts are opt-in.

The core packages include tree-sitter CLI and WinLibs GCC for Neovim's native parsers.
Language-specific toolchains, advanced Yazi preview dependencies,
Ollama and GUI applications are separate choices. Run `:checkhealth` in Neovim to see the
requirements for enabled plugins. Zsh, Sheldon, tmux, Atuin and Linux desktop customizations
remain in the Unix/WSL setup. Native configuration does not manage secrets or cleanup commands;
WSL provisioning runs the Linux playbook, while the coding-agent installers manage their
own integrations below.

Validate Windows config installation with `powershell.exe -NoProfile -File .\windows\test-setup.ps1`.
This checks dry runs, backup preservation, junctions and repeated installation in temporary folders,
explicitly using `-SkipWsl` to avoid WSL/OS changes.
`windows/test-fonts.ps1` checks font registration in an isolated HKCU key, preserving unrelated
values across repeated runs, also with `-SkipWsl`. It installs from a local fixture archive; add
`-Download` to fetch the real one. Run
`powershell.exe -NoProfile -File .\windows\test-bootstrap-wsl.ps1` (or use `pwsh` instead)
to check bootstrap orchestration in a copied, minimal repository with a harmless WSL stub;
it does not invoke real WSL, install packages or restart Windows. After installing, run
`pwsh -ExecutionPolicy RemoteSigned -File .\windows\test-profile.ps1` for the installed-tool and shell smoke test.
The path override parameters are independent: `HomeDirectory` sets the backup location;
use `ProfilePath`, `LocalAppDataDirectory`, `RoamingAppDataDirectory` and `FontRegistryPath`
explicitly to isolate a test installation.

### macOS and Linux

```bash
# Clone the repository
git clone https://github.com/yordan-kanchelov/dotfiles.git ~/dotfiles
cd ~/dotfiles

# Installs Ansible (and Homebrew on macOS), then runs setup.yml.
# On Linux it asks for your sudo password (apt/pacman, login shell).
./bootstrap.sh
```

Afterwards, re-run the playbook directly:

```bash
ansible-playbook setup.yml -K    # Linux
ansible-playbook setup.yml       # macOS
```

The run also creates `~/.secrets` (mode 600) from a template of commented-out placeholder tokens, which
`.zprofile` sources on login — uncomment and fill in the ones you use. It is written only when missing, so
re-runs never overwrite it.

### Ubuntu on WSL 2

The root `bootstrap.ps1` includes this step after native Windows configuration by default.
To run only the WSL launcher from Windows PowerShell, install WSL/Ubuntu and run the Linux
Ansible playbook, followed by native Windows agent provisioning through `windows.yml`:

```powershell
.\windows\setup-wsl.ps1 -WhatIf
.\windows\setup-wsl.ps1
# Optional: restart automatically when required and continue after Windows login
.\windows\setup-wsl.ps1 -RestartAndResume
```

Windows may require a restart after enabling WSL. By default the launcher saves its options
under `%LOCALAPPDATA%\dotfiles`, registers one per-user RunOnce continuation and prints the
manual resume command, **without restarting Windows**. Restart manually when convenient;
after login, a visible PowerShell console resumes with the saved distribution, repository,
ref and Ollama choice. The saved default does not grant permission for later automatic restarts.
`-RestartAndResume` explicitly opts into immediate restart when required, without forcibly
closing applications; it permits at most two automatic restarts. Root bootstrap reports
`RestartRequired`/`RestartScheduled` as unfinished WSL setup, never as full setup completion.
Installing Microsoft.WSL or enabling the Windows VirtualMachinePlatform feature may open a UAC
prompt for a narrow elevated package-and-feature helper, which does not restart Windows. Linux provisioning stays under
the original Windows user and their normal Ubuntu account, not the elevated helper.
Ubuntu account creation and sudo passwords remain interactive. Account creation opens in
a separate Ubuntu window; setup detects the normal user and continues automatically.
No passwords are stored.
On Ubuntu 26.04, setup selects `/usr/bin/sudo.ws` when available to avoid the
`sudo-rs` password-prompt incompatibility; the system sudo default is preserved.
Bootstrap checks whether that same sudo implementation is genuinely passwordless,
ignoring temporary cached credentials, so Ansible requests your password when required.
Enter it only in the local setup terminal; setup never saves it.
Provisioning logs are kept at `~/.local/state/dotfiles/ansible-setup.log` inside Ubuntu,
so a failed task can be inspected even after the setup console closes.
Open Ubuntu once to create your normal Linux username and password if requested, then rerun.
The launcher clones the repo into Ubuntu's own `~/dotfiles` filesystem (not `/mnt/c`),
and calls `bootstrap.sh`, which installs Ansible and runs `setup.yml`. Existing clean
checkouts are fast-forwarded; local changes or another branch are never discarded.
Use `-Ref <branch>` to provision Ubuntu from an unmerged branch.

Ansible detects WSL, preserves existing `/etc/wsl.conf` settings while enabling systemd
and setting the default Linux user, and installs the Ubuntu Zsh/tmux/Atuin stack.
If WSL settings change, close Ubuntu after setup and run `wsl --terminate Ubuntu` to apply them.
The launcher skips the large Ollama download by default; use `-IncludeOllama` to include it.
Linux desktop applications remain opt-in via the existing `--tags desktop` workflow.

Herdr App and `herdr-core` (`hc`) are also installed natively inside Ubuntu/WSL by `setup.yml`
through `scripts/install-herdr-app.sh` (upstream releases at `releases.herdr.dev`). Both
`herdr-app` and `hc` are placed in `~/.local/bin`, which `.zprofile` adds to PATH. Update with
`herdr-app do app.check_updates` / `herdr-app do app.update` or `hc update`.

### Native Windows coding-agent CLIs

Codex, Claude Code, Herdr App (`herdr-app`), and `herdr-core` (`hc`) are installed **on Windows**,
using their upstream Windows installers. Existing working native installations are preserved. The
installer repairs the user's persistent Windows PATH and checks each command from a fresh Windows
PowerShell process. It does not install Linux agents, npm globals or bubblewrap.

```powershell
.\windows\install-agents.ps1 -WhatIf
.\windows\install-agents.ps1
```

Ansible can manage the same Windows tools from Ubuntu/WSL without configuring WinRM:

```bash
ansible-playbook windows.yml          # installs/verifies native Windows tools via powershell.exe
ansible-playbook windows.yml --check  # previews changes
```

This uses WSL interop to run the Windows installer as your Windows user; Ansible itself
runs inside Ubuntu. It requires Windows interop to be enabled in WSL. Linux terminal tools
remain managed by `setup.yml`. Sign in to each CLI separately; no credentials are copied.

The repository no longer ships or deploys Claude/Codex instructions, configuration,
commands, or rules. Separately, Herdr setup installs two bundled skills into each installed
harness profile: the App/core router (`agent-setup/universal/skills/herdr-core/`) and the rules
for running other agents from Herdr (`agent-setup/universal/skills/herdr-agents/`). The router
loads the current `hc --skill` and `herdr-app --skill` manuals directly from the installed
binaries. Herdr App/core tracks agent state natively through OSC 7501 and does not install
standalone TUI hook integrations. Herdr setup converts whole-directory skills links to local
copies so updates do not write back through old symlinks. Re-running skips matching files and
repairs drifted copies.

Older setups linked `~/.claude` and `~/.codex` paths into those bundles. On macOS and
Debian/Ubuntu, `setup.yml` (tags `symlinks` and `herdr`) runs `scripts/migrate-agent-links.sh`,
which replaces each such link with a local copy restored from Git history; a link whose
content is not in history is removed with a warning. Native Windows has no such step.
Herdr's own migration there needs readable link targets, so replace dangling links to the
removed bundles by hand.

On macOS and Debian/Ubuntu (including WSL), `setup.yml` installs Herdr App and `herdr-core`
(`hc`) and copies both Herdr skills to installed Claude, Codex, Pi, Hermes, OpenCode, and
Antigravity (`agy`) profiles. It does not install agent CLIs. Run this step through Ansible,
inspect planned changes, or select individual harnesses:

```bash
ansible-playbook setup.yml --tags herdr
bash scripts/install-herdr-app.sh --check
bash scripts/install-herdr.sh --check
bash scripts/install-herdr.sh
bash scripts/install-herdr.sh pi hermes
```

For native Windows, `install-agents.ps1` includes this step automatically. It can also
be run separately, with optional `-Targets claude` or `-Targets codex`:

```powershell
.\windows\install-herdr.ps1 -WhatIf
.\windows\install-herdr.ps1
```

Pinned Herdr App mods, prefix keys, and the focus layout live in [agent-setup/herdr-app](agent-setup/herdr-app/README.md).
Agent routing rules live in [agent-setup/universal/README.md#herdr](agent-setup/universal/README.md#herdr).

Windows agent setup also adds `Herdr.lnk` to your user Startup folder pointing directly to
`herdr-app.exe`. Configure it separately with `./windows/set-herdr-autostart.ps1` (supports
`-WhatIf`); remove the shortcut from `shell:startup` to disable it.

**Windows Terminal** is installed by `bootstrap.ps1` and selected as the current user's
default terminal by `windows.yml`. Its Dotfiles PowerShell profile uses the installed
Nerd Font and shared theme. Use `-SkipTerminal` with `bootstrap.ps1` to omit its configuration.

The Windows PowerShell profile includes tmux-style shortcuts backed by Herdr App and `herdr-core` (`hc`):

| Shortcut | Windows behavior |
| --- | --- |
| `tn <name>` | Run a named terminal in `herdr-core` (`hc run --name <name>`) |
| `ta <name>` | Attach to an existing terminal (`hc attach <name>`) |
| `tls` | List live terminals (`hc ls`) |
| `tk <name>` | Kill a named terminal (`hc kill <name>`) |
| `tkill` | Stop the current `herdr-core` server and its terminals, with confirmation |
| `tren` | Explain that `herdr-core` does not rename live terminals |
| `tnw` | Open a new tab in the current Herdr App space (`herdr-app do tab.new`) |
| `th` / `tv` | Split the current Herdr App pane right or down (`herdr-app do pane.split`) |
| `tkp` | Exit the current shell, just like the Linux alias |

`tnw`, `th`, and `tv` must run inside Herdr App/core (`HC_TERMINAL_ID` set).
Run `reload` in an existing PowerShell session, or open a new PowerShell terminal,
to load profile changes. These shortcuts do not replace the Linux tmux aliases.

**Tailscale** is included by default in the native Windows package list and `windows.yml`.
Installation verifies `tailscale.exe` on the persistent Windows PATH. Sign in to your tailnet
separately; setup does not automatically authenticate or change tailnet preferences.

## Omarchy

Omarchy keeps its own Bash, prompt, theme, Neovim, terminal and tmux defaults. The playbook only layers
personal config on top, so Omarchy updates keep working:

- **Bash** — `omarchy/bash/personal.bash`, linked to `~/.config/dotfiles/bash/` and sourced from a marked
  block at the end of `~/.bashrc`: vi mode (with Omarchy's inputrc re-bound for it), the tmux aliases
  (`ta tn tls tk tkill tren tnw th tv tkp`), `l`, `lg`, `vim`, `sw`, `:q`, `reload`, `y`, `fvim`, `cat`
  (bat/glow/viu), `clear` (also drops tmux scrollback), the `claude` session-id wrapper tmux-resurrect relies
  on, `cleanc`/`cleanp`, `PNPM_HOME`, `~/.secrets`, and Atuin on Ctrl-R and Up (via `bash-preexec`).
  `sw` expects `sync-worktrees` on `PATH`; the playbook installs it on macOS and Debian/Ubuntu only.
  Omarchy's `ls`, `c` and prompt are left alone.
- **tmux** — `omarchy/tmux/tmux.conf`, linked to `~/.config/dotfiles/tmux/` and sourced from a marked block
  at the end of Omarchy's `~/.config/tmux/tmux.conf`. It adds the plugins (TPM in
  `~/.config/tmux/plugins`: sensible, yank, open, vim-tmux-navigator, thumbs, fzf, fzf-url, floax,
  resurrect, continuum) and the personal bindings (prefix `h/j/k/l` panes, `H/J/K/L` resize, `| - " %`
  splits, `Tab`, `S`, `X`, `o`, `e`) without touching the status bar or theme. Omarchy's own bindings (`v`,
  `x`, `q`, `r`, `?`, the Alt keys) still work; its prefix `h`/`k` are replaced by pane navigation.
- **Atuin** — `.config/atuin` is linked; `atuin` and `bash-preexec` are installed with pacman.

`./bootstrap.sh` detects `ID=omarchy`, installs Ansible with `omarchy pkg add` if needed, and runs the same
playbook (`-K` for pacman). Open a new shell afterwards. Omarchy's *Update → Config → Tmux* resets
`~/.config/tmux/tmux.conf`; re-run `ansible-playbook setup.yml --tags tmux` to put the block back.
To undo a layer, delete its marked block.

## What's Included

### Terminal & Shell
- **ZSH** with sheldon plugin manager
  - Syntax highlighting
  - Auto-suggestions
  - Vi-mode with visual feedback
  - Directory jumping with zoxide
  - Command history sync with atuin
- **Starship** prompt - Fast, customizable, cross-shell prompt
- **Tmux** with sensible defaults and plugin manager

### Development Tools
- **Neovim** with **LazyVim** - Modern vim with pre-configured IDE features
  - LSP support for intelligent code completion
  - Treesitter for advanced syntax highlighting
  - Fuzzy finding with the Snacks picker
  - Custom keybindings and plugins
- **Lazygit** - Terminal UI for git
- **GitHub CLI** (`gh`) - GitHub from the command line
- **fnm** - Fast Node.js version manager
- **[sync-worktrees](https://github.com/yordan-kanchelov/sync-worktrees)** (`sw`) - one checkout per remote
  branch. It runs on its own Node 24 while the default stays 22, and its MCP server is registered with
  Claude Code and Codex when they are installed
- Language support: Go, Python, Rust

### Modern CLI Utilities
- **bat** - `cat` with syntax highlighting
- **eza** - Modern `ls` replacement
- **ripgrep** (`rg`) - Fast file search
- **fzf** - Fuzzy finder for everything
- **yazi** - Terminal file manager with shell drop-in, Git-root jump, Quick Look, and tab-safe quit
- **atuin** - Sync shell history across machines
- **zoxide** - Smarter `cd` command

### Fonts
Downloaded from the [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) release on first run, not stored
in this repository. A family that is already installed is left as it is.
- 0xProto Nerd Font
- FiraCode Nerd Font (macOS and Linux)
- RobotoMono Nerd Font (macOS and Linux)

## Running the Playbook

| Want | Run |
|---|---|
| Everything | `ansible-playbook setup.yml -K` (`-K` only on Linux) |
| Configs only, no packages | `ansible-playbook setup.yml --skip-tags packages` |
| Just the dotfile copies / fonts / tmux / secrets | `ansible-playbook setup.yml --tags symlinks` (or `fonts`, `tmux`, `secrets`) |
| Skip the 1.4 GB ollama build (Linux) | `ansible-playbook setup.yml -K --skip-tags ollama` |
| Refresh Herdr's skill and integrations for installed agents | `ansible-playbook setup.yml --tags herdr` |
| sync-worktrees and its MCP server for Claude Code and Codex | `ansible-playbook setup.yml --tags sync-worktrees` |
| WSL settings only (`/etc/wsl.conf`: systemd, default user) | `ansible-playbook setup.yml -K --tags wsl` |
| Linux desktop: Ulauncher, Ghostty, Bitwarden, draw.io, Flameshot, Cinnamon hot corners/hotkeys, xbindkeys | `ansible-playbook setup.yml -K --tags desktop` (never runs unless asked; needs a graphical session) |
| Dry run (on an already set-up machine; `-K` on Linux) | `ansible-playbook setup.yml --check --diff` |
| Verify | Run it again and expect `changed=0` |

`./bootstrap.sh` passes extra arguments through, so `./bootstrap.sh --tags symlinks` works too.

Dotfiles are copied into `$HOME`, not linked, and only when missing. Existing files are never overwritten, so per-machine edits (installer PATH lines, local tweaks) stay put. Older links into the repo are replaced by copies. To pick up a later repo change on a set-up machine, merge it into the live file by hand.

## Configuration

### Adding New Packages
- `brew_packages.yml` — Homebrew `formulae:` (grouped by category) and `casks:`. Used on both macOS and Linux
  (casks are macOS-only; the GUI apps that have a Linux build are installed from upstream .debs by `tasks/desktop.yml`).
- `vars/Debian.yml` — the apt package list, plus the formulae brew must not install on Linux.

### Directory Structure
```
.
├── bootstrap.sh          # Installs Ansible, runs setup.yml
├── bootstrap.ps1         # Native Windows setup, then Ubuntu/WSL through windows/setup-wsl.ps1
├── setup.yml             # The playbook: dotfile allowlist, package/font/tmux/secrets tasks
├── windows.yml           # Run from WSL: native Windows agent CLIs, Tailscale, default terminal
├── requirements.yml      # The community.general collection the playbook needs
├── tasks/
│   ├── become.yml        # Classic sudo for Ansible where sudo-rs is the default (Ubuntu 26.04)
│   ├── symlinks.yml      # Copy dotfiles that are missing
│   ├── wsl.yml           # /etc/wsl.conf: systemd and default user
│   ├── debian.yml        # apt, zsh login shell, Homebrew on Linux, ollama
│   ├── omarchy.yml       # Omarchy: pacman packages, Bash/tmux layers, TPM
│   └── desktop.yml       # Linux desktop apps and Cinnamon settings (--tags desktop)
├── vars/
│   ├── Darwin.yml        # macOS paths
│   ├── Debian.yml        # Linux paths, apt packages, brew exclusions
│   └── Omarchy.yml       # Omarchy links
├── brew_packages.yml     # Homebrew formulae & casks
├── files/                # The ~/.secrets template
├── windows/              # WinGet package list, PowerShell profile, WSL launcher, agent installers, tests
├── scripts/              # Herdr and sync-worktrees installers, retired-link migration, agent-setup bundle tool, comment ratchet, regression tests
├── agent-setup/          # Agent plugins, skills and setup guides (not deployed by the playbook)
├── docs/                 # Architecture decision records (adr/) and dated research notes
├── .github/              # CI workflows, plus the Mint and sudo-compatibility plays they run
├── .config/              # Modern tool configs
│   ├── nvim/             # LazyVim configuration
│   ├── starship.toml     # Starship prompt
│   ├── ghostty/          # Ghostty terminal
│   ├── atuin/            # Shell history
│   ├── sheldon/          # Zsh plugin manager
│   └── yazi/             # Terminal file manager
├── zsh/                  # .zprofile, .zshrc, .zshrc.core
├── omarchy/              # Bash and tmux layers on top of Omarchy's defaults
├── tmux/                 # .tmux.conf
└── xbindkeys/            # Linux mouse-button / tiling bindings
```

### Backup Location
Existing files are backed up to `~/.dotfiles_backup/` with timestamps.

## Requirements

- macOS, a Debian/Ubuntu-based Linux (apt), or Omarchy; sudo on Linux
- Internet connection for package downloads

## Development

```bash
ansible-playbook setup.yml --syntax-check
ansible-lint                     # with ansible-core: ansible-galaxy collection install -r requirements.yml first
shellcheck bootstrap.sh
```

The regression scripts under `scripts/` and `windows/` run without provisioning anything; `AGENTS.md` lists them.

CI runs `bootstrap.sh` and the playbook on macOS and Ubuntu, then runs the playbook a second time and fails
unless it reports `changed=0`. A third job checks the Linux Mint release resolution the desktop tasks depend
on, which no runner can cover directly, and a lint job runs `ansible-lint`, ShellCheck and the agent-setup
bundle checks. A second workflow covers the Windows scripts, sudo compatibility on Ubuntu 26.04 and the
remaining regression scripts.

## Customization

1. **Shell Configuration**: Edit `zsh/.zshrc.core` for ZSH customizations
2. **Neovim/LazyVim**: Customize in `.config/nvim/lua/plugins/` for additional plugins
3. **Tmux**: Modify `tmux/.tmux.conf` for tmux settings
4. **Starship Prompt**: Customize `.config/starship.toml`
5. **Package List**: Update `brew_packages.yml` (and `vars/Debian.yml` for apt) with your preferred tools

## Troubleshooting

### Setup Issues
- Check `~/.dotfiles_backup/` for backed up files
- `-K` prompts for your sudo password; without it the apt and login-shell tasks fail
- Run with `-v` for module output, `--check --diff` to see what would change

## License

MIT License - See [LICENSE](LICENSE) file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Acknowledgments

This setup is inspired by the dotfiles community and includes configurations adapted from various sources. Special thanks to all the creators of the amazing tools included in this setup.
