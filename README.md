# Dev Container dotfiles

These dotfiles keep the image's toolchain and use its Oh My Zsh and Powerlevel10k
when present. The image owns updates. No extra Oh My Zsh plugins are required.
The [Mac setup](https://github.com/trevordcampbell/mise-setup) uses the same
prompt layout and shortcuts, with extra cloud and Kubernetes context on the host.

| Shortcut | With eza | With native ls |
| --- | --- | --- |
| `l` | Hide Git-ignored files | Standard listing |
| `la` | Include hidden files | Include hidden files |
| `ll` / `lla` | Long format / include hidden files | Long format / include hidden files |
| `lt` / `lta` | Tree / include hidden files | Recursive listing / include hidden files |

When installed, fzf provides its own Bash and Zsh bindings. Older images can
supply the corresponding home-directory integration file. The checkout at
`~/dotfiles` also provides `dotfiles status` and `dotfiles diff`.

## Connecting an editor

On Macs using [mise-setup](https://github.com/trevordcampbell/mise-setup), the
[managed editor setting](https://github.com/trevordcampbell/mise-setup/blob/main/dotfiles/devcontainers.json)
sets `dotfiles.repository` in Grok Build and VS Code. Check its status on the Mac
with `mise run maintenance:health` or `mise run maintenance:check`. The Mac's
14-day cache policy only affects its own Mise cache.

For other hosts, set **Dotfiles: Repository** to
`https://github.com/trevordcampbell/dotfiles-devcontainer` and keep the default
target `~/dotfiles`. The Dev Containers installer links `.bashrc`, `.zshrc` and
`.p10k.zsh` in the remote user's home directory during container setup.

An existing checkout keeps its own Git remote. Check it with
`git -C ~/dotfiles remote get-url origin` before pulling. If it points to
the archived Mac repository, stop and review any local edits before migrating.
Changing the host setting alone leaves existing containers and volumes untouched.

The Node version segment remains enabled when a separate Node executable is
installed. Bun compatibility links are detected by their resolved executable path,
without launching a runtime or changing the image's toolchain.

Run the regressions inside a Linux devcontainer that supplies Zsh and
Powerlevel10k, with Bash, util-linux `script`, and GNU `timeout` available:

```sh
bash test-shortcuts.sh
bash test-prompt-runtime.sh
bash test-shell-startup.sh
bash test-first-prompt-input.sh
```

These commands also work through plain `docker exec` or a headless test runner;
an existing terminal is not required. The startup test allocates a controlling
terminal when needed so Zsh job control and gitstatus initialize normally. It
checks the real Bash/Zsh configuration and preserves the installed toolchain paths.

The runtime-selection test records every stub invocation and requires an empty
log after each case, even if the prompt ignores a command's error status or output.
It covers Bun's Node alias, a separate Node executable, and a Node-only image.

The first-prompt regression launches interactive Zsh in a temporary home and
package directory. A fake Bun-backed Node command reproduces the offending probe's
input consumption. The test queues a command before the first prompt, requires
Powerlevel10k to be loaded, asserts that the command executed, and rejects any
runtime probe. It uses an evaluated output marker to distinguish execution from
terminal echo and a timeout to bound hangs. Temporary homes, logs, and fixtures
are removed on exit; installed dotfiles and runtimes are not changed.


GitHub Actions runs the four checks in a clean Ubuntu container with pinned Oh My Zsh
and Powerlevel10k checkouts. The shortcut test exercises both listing backends
with filenames containing spaces. A clean checkout of this repository can pick up changes
with `git -C ~/dotfiles pull --ff-only`. Open a new terminal to load them.

## Keeping the checks current

The Ubuntu 24.04 test installs no tools in existing containers. Normal runs
exercise pinned Oh My Zsh and Powerlevel10k commits in a disposable home.
The Tuesday check also tests their current upstream branches. To run both
versions on demand, select **Verify container shells** and enable **upstream**.

Arbitre checks workflow and Dependabot configuration in a separate Linux job.
Dependabot checks the action pins daily after a one-day cooldown. Following a
successful pull request run, a separate workflow reads the proposed changes
as data and checks each replacement against the publisher’s latest stable
commit. Only verified pin changes merge automatically. The merged revision is
tested again. Image version changes remain a separate compatibility decision.
