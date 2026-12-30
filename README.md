One [mise config](config/config.toml) provisions Apple Silicon Macs and Debian-based operating systems.

Machine-specific overrides or anything sensitive should be in untracked files like `~/.zshrc.local`, for example.

## Setting up a new machine

Install Git and curl first. On macOS, install [Homebrew](https://brew.sh/) and follow its shell setup instructions. On Ubuntu, enable Universe and run `sudo apt update && sudo apt install git curl`.

Set up [GitHub SSH access](https://docs.github.com/en/authentication/connecting-to-github-with-ssh), then run the following:

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise bootstrap --adopt git@github.com:groundboi/dotfiles.git --dry-run
mise bootstrap --adopt git@github.com:groundboi/dotfiles.git
```

If mise reports conflicting files, review and back them up before adopting. Open a new Zsh session afterward. If Ubuntu's GitHub CLI asks for authentication, run `gh auth login` and then `mise bootstrap` again for `gh-dash`.

## Updating dotfiles

Edit the live file, then save a local checkpoint and sync it:

```sh
mise dot status
mise dot save && mise dot sync
```

Optionally, look at `mise dot history` before publishing.

## Pulling dotfile changes

```sh
mise dot sync && mise dot pull
```

Since the mise config itself is a dotfile, and it specifies packages, macOS preferences, etc., you may want to run a `mise bootstrap` after to get any new packages.

## Updating software

Run `devupdate` in Zsh. It updates standalone mise, Homebrew packages, rustup, uv tools, GitHub CLI extensions, Oh My Zsh, its plugins and Neovim plugins and parsers when available. On Ubuntu, update system packages separately with `sudo apt update && sudo apt upgrade`.

## Quick reference

| Goal | Command |
| --- | --- |
| Track a new dotfile | `mise dot track ~/.example` |
| Stop tracking a dotfile | `mise dot untrack ~/.example` |
| Check tracked files and sync state | `mise dot status` |
| Review checkpoints | `mise dot history` |
| Check the remote | `mise dot origin` |
| Check the setup | `mise bootstrap status` |
| Check packages | `mise bootstrap packages status` |
| Check macOS preferences | `mise bootstrap macos defaults status` |
| Diagnose mise | `mise doctor` |
