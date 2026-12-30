# Dotfiles

One [mise config](config/config.toml) provisions my Apple Silicon Mac and Ubuntu 24.04 or 26.04. I edit [dotfiles](home/) in place, sync them manually with GitHub and use `devupdate` in Zsh for software updates.

## Set up a new machine

Install Git and curl first. On macOS, run `xcode-select --install`, install [Homebrew](https://brew.sh/) and follow its shell setup instructions. On Ubuntu, enable Universe and run `sudo apt update && sudo apt install git curl`.

Set up [GitHub SSH access](https://docs.github.com/en/authentication/connecting-to-github-with-ssh) so you can push as well as pull. Install a recent standalone mise, preview the files, then adopt the setup once.

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise bootstrap --adopt git@github.com:groundboi/dotfiles.git --dry-run
mise bootstrap --adopt git@github.com:groundboi/dotfiles.git
```

If mise reports conflicting files, review and back them up before adopting. Open a new Zsh session afterward. If Ubuntu's GitHub CLI asks for authentication, run `gh auth login` and then `mise bootstrap` again for gh-dash.

## Edit and publish

Edit the live file, then save a local checkpoint and sync it.

```sh
nvim ~/.zshrc
mise dot status
mise dot save && mise dot sync
```

**This repository is public.** Sync publishes saved history, including intermediate checkpoints. Keep secrets and machine-specific overrides in untracked files like `~/.zshrc.local`, `~/.gitconfig.local` and `~/.config/mise/config.local.toml`. Check `mise dot history` before publishing.

## Pull changes

```sh
mise dot sync && mise dot pull
```

Sync publishes saved changes and fetches incoming ones. Pull writes the fetched files. Reopen your shell for shell changes. If packages, repositories or preferences changed, review and apply them separately.

```sh
mise bootstrap --dry-run
mise bootstrap
```

## Update software

Run `devupdate` in Zsh. It updates standalone mise, Homebrew packages, rustup, uv tools, GitHub CLI extensions, Oh My Zsh, its plugins and Neovim plugins and parsers when available. On Ubuntu, update system packages separately with `sudo apt update && sudo apt upgrade`.

Homebrew manages Ruff and ty on macOS. On Ubuntu, uv manages both and Bun installs the language servers. Bootstrap installs missing tools. Use the native updaters for upgrades.

## Quick reference

| Goal | Command |
| --- | --- |
| Track a new file | `mise dot track ~/.example` |
| Stop tracking a file | `mise dot untrack ~/.example` |
| Check tracked files and sync state | `mise dot status` |
| Review checkpoints | `mise dot history` |
| Check the remote | `mise dot origin` |
| Check the setup | `mise bootstrap status` |
| Check packages | `mise bootstrap packages status` |
| Check macOS preferences | `mise bootstrap macos defaults status` |
| Diagnose mise | `mise doctor` |

The live config is `~/.config/mise/config.toml`. Mise stores it under `config/`, maps `home/` to your home directory and maintains `.mise-history/`. Edit this README in a regular Git checkout.
