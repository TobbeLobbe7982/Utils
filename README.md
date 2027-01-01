# Linux Utilities

A collection of personal Linux administration utilities, maintained in Git and installed as symbolic links in `~/bin`.

## Repository structure

```text
Utils/
├── README.md
├── install.sh
├── install.conf
├── Git/
│   ├── git_status
│   ├── git_status_details
│   └── lib/
│       └── git_status_core
├── Wireguard/
│   ├── wireguard_start
│   ├── wireguard_stop
│   └── wireguard_status
└── Netspeed/
```

The installer links executable files from repository subdirectories into `~/bin`. The `lib` directory contains internal code and must not be installed as standalone commands.

## 1. Prerequisites

On Ubuntu or Linux Mint, install the tools used by these utilities:

```bash
sudo apt update
sudo apt install git wireguard-tools curl
```

The WireGuard scripts require an existing, working `/etc/wireguard/wg0.conf` on each machine. **Never commit private keys or the live VPN configuration to Git.**

For SSH-based GitHub access, configure your GitHub SSH key before cloning. Alternatively, use the HTTPS clone URL.

## 2. Clone the repository

On a new machine:

```bash
mkdir -p ~/GIT
cd ~/GIT
git clone git@github.com:TobbeLobbe7982/Utils.git
```

If `~/GIT/Utils` is already your Git working copy, **do not clone over it**. Continue with the next step.

## 3. Configure directory exclusions

Edit `~/GIT/Utils/install.conf` to list directory **names**, one per line. For example:

```text
# Directories excluded from automatic installation
# One directory name per line

tests
development
archive
Netspeed
lib
```

- Blank lines and lines beginning with `#` are ignored.
- Matching is case-sensitive and applies at any depth.
- `.git` is always excluded by the installer, even when not listed.
- The installer stops with an error if `install.conf` is missing.
- Previously created links are **not removed** when a directory is excluded later.

Do not edit the installer code just to change the exclusion list.

## 4. Install the utilities

Run as your **normal user**, not with `sudo`:

```bash
cd ~/GIT/Utils
bash -n install.sh
bash install.sh --dry-run
```

Review the proposed links, then install:

```bash
bash install.sh
```

The installer creates `~/bin` if necessary, skips existing correct links and does not overwrite conflicting files or links. It does not install dependencies or create VPN configurations.

## 5. Add ~/bin to PATH and activate it

Check your current search path:

```bash
printf '%s\n' "$PATH"
```

If `$HOME/bin` is missing, add this line to `~/.bashrc` **once**:

```bash
export PATH="$HOME/bin:$PATH"
```

You can edit the file with:

```bash
nano ~/.bashrc
```

**Activate the change in the current terminal:**

```bash
source ~/.bashrc
```

If needed, clear Bash's remembered command locations:

```bash
hash -r
```

Verify that the installed commands are found:

```bash
command -v wireguard_status
command -v git_status
command -v git_status_details
```

They should resolve to paths under `~/bin`. New Bash terminals normally load `~/.bashrc` automatically. Running `source ~/.bashrc` **inside** `install.sh` would not update the terminal that launched it, so activation is a separate step when PATH has changed.

## 6. WireGuard utilities

| Command | Purpose |
| --- | --- |
| `wireguard_start` | Start the `wg0` tunnel |
| `wireguard_stop` | Stop the `wg0` tunnel |
| `wireguard_status` | Show VPN status, routes and public IPv4 address |

Check script permissions and links:

```bash
ls -l ~/GIT/Utils/Wireguard/
ls -l ~/bin/wireguard_*
```

If needed, make the scripts executable and rerun the installer:

```bash
chmod +x ~/GIT/Utils/Wireguard/wireguard_start
chmod +x ~/GIT/Utils/Wireguard/wireguard_stop
chmod +x ~/GIT/Utils/Wireguard/wireguard_status
cd ~/GIT/Utils
bash install.sh
```

Start, inspect and stop the tunnel:

```bash
wireguard_start
wireguard_status
wireguard_stop
```

Start and stop may ask for a password through `sudo`.

### Network verification

When connected to the home LAN (`192.168.10.0/24`), verify that local traffic uses the local interface:

```bash
ip route get 192.168.10.201
ping -c 4 192.168.10.201
```

On the laptop used to develop these scripts, the expected local interface was `wlp0s20f3`. Other machines may differ.

With WireGuard active, inspect the tunnel and public IPv4 address:

```bash
sudo wg show
ip route get 1.1.1.1
curl -4 --connect-timeout 5 --max-time 10 https://ifconfig.me
```

Compare the public IP address with the expected VPN exit address. A recent handshake alone does not prove that all internet traffic is protected; verify routing and leak protection before relying on an untrusted network.

## 7. Git status utilities

Two user-facing commands share one implementation:

| Command | Purpose |
| --- | --- |
| `git_status` | Summary of repositories, branches and change counts |
| `git_status_details` | Same summary plus names of changed/untracked files |

The wrappers are in `Git/`; their shared implementation is `Git/lib/git_status_core`. Keep `lib` in `install.conf` so the internal program is not installed as a separate command.

### Verify executable permissions and install

```bash
cd ~/GIT/Utils
chmod +x Git/git_status Git/git_status_details
bash install.sh --dry-run
bash install.sh
command -v git_status
command -v git_status_details
```

The wrappers resolve their **real file location**, even when launched through symbolic links in `~/bin`, before invoking `Git/lib/git_status_core`. If you see an error mentioning `~/bin/lib/git_status_core`, update the wrappers to versions that use `readlink -f`.

### Usage

Scan all repositories below `~/GIT`:

```bash
git_status
git_status_details
```

Or supply a different root directory:

```bash
git_status /srv/projects
git_status_details /srv/projects
```

### Understanding the columns

| Column | Meaning |
| --- | --- |
| `Repository` | Repository path relative to the search root |
| `Branch` | Current branch |
| `Staged` | Files with changes added to the Git index |
| `Modified` | Tracked files with unstaged changes |
| `Untracked` | Files not yet tracked by Git |
| `Ahead` | Local commits not in the configured upstream |
| `Behind` | Upstream commits not present locally |

`Untracked` counts **individual files**, while the ordinary `git status` command may group an untracked directory into one entry. A dash (`-`) in `Ahead` or `Behind` means that no usable upstream comparison is available.

The utilities do **not** run `git fetch`, `pull`, `push`, `add` or `commit`. Ahead/behind uses locally stored upstream information, which may be outdated until a separate `git fetch` is performed.

## 8. Update utilities on another computer

```bash
cd ~/GIT/Utils
git status
git pull
bash install.sh --dry-run
bash install.sh
```

Review local changes before running `git pull`. Existing symbolic links normally continue to work after updating their target scripts. New utilities may require a new installation run. PATH setup is normally a one-time task per machine.

## 9. Commit and publish changes

Review what changed:

```bash
cd ~/GIT/Utils
git status
git diff
```

Stage only the intended files, for example:

```bash
git add README.md install.sh install.conf Git/ Wireguard/
git diff --cached --stat
git commit -m "Update Utils documentation and scripts"
git push
```

Commit only when changes exist. Never add private keys, credentials, or machine-specific secrets.

To verify that Git stores executable permissions for the wrappers:

```bash
git ls-files --stage Git/
```

The two wrappers should show mode `100755`. The internal `git_status_core` can remain non-executable (`100644`) because the wrappers invoke it with Bash.

## Notes

- The installer creates links; it does not delete old links or replace conflicting files.
- Scripts installed by symbolic link are updated automatically when their source files change.
- `install.conf` controls installer exclusions, not which repositories the Git status tools scan.
- The example home-network addresses and interface names are specific to one laptop and should be adjusted on other machines.
