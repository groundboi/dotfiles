One [mise config](config/config.toml) provisions Apple Silicon Macs and Debian-based operating systems.

Machine-specific overrides or anything sensitive should be in untracked files like `~/.zshrc.local`, for example.

## Setting up a new machine

Install `git` and `curl` first. On macOS, install [Homebrew](https://brew.sh/) and follow its shell setup instructions. On Ubuntu, enable Universe and run `sudo apt update && sudo apt install git curl`.

Set up [GitHub SSH access](https://docs.github.com/en/authentication/connecting-to-github-with-ssh), then run the following:

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise bootstrap --adopt git@github.com:groundboi/dotfiles.git --dry-run
mise bootstrap --adopt git@github.com:groundboi/dotfiles.git
```

## Updating dotfiles

Edit the dotfile, then save a local mise "checkpoint" and sync it:

```sh
mise dot status
mise dot save && mise dot sync
```

To use your own commit message, add `-d` to the save command.

```sh
mise dot save -d "Update Finder preferences" && mise dot sync
```

Optionally, look at `mise dot history` before publishing.

## Pulling dotfile changes

```sh
mise dot sync && mise dot pull
mise bootstrap
```

The `mise bootstrap` command above is optional. It's there because the mise config itself is a dotfile, and it specifies packages, macOS preferences, etc., so you may want to run it to get new packages for exmaple. Also note that `mise bootstrap` is idempotent.

## Updating software

```sh
devupdate
```

The above is a `zsh` function that will update mise, homebrew packages, uv tools, and other dev software.

## Mise quick reference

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
| Preview a file rollback | `mise dot rollback ~/.zshrc --dry-run` |
| Restore the previous saved version | `mise dot rollback ~/.zshrc` |
| Restore one file from checkpoint <num> | `mise dot rollback ~/.zshrc --to <num>` |
| Restore all tracked files from checkpoint <num> | `mise dot rollback --all --to <num>` |
| Undo the rollback | `mise dot undo` |
