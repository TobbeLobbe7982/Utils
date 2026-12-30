# Linux Utilities

A collection of personal Linux administration utilities, maintained in Git.

## Repository structure

```text
Utils/
├── install.sh
├── README.md
├── Wireguard/
│   ├── wireguard_start
│   ├── wireguard_stop
│   └── wireguard_status
└── Netspeed/
```

The `install.sh` script creates symbolic links in `~/bin` to executable files in the repository's subdirectories. Directories configured in `EXCLUDE_DIRS` are skipped. Existing files and conflicting links are not overwritten.

## 1. Prerequisites

On the target Linux computer, ensure that Git and Bash are available. WireGuard tools are required to run the WireGuard commands, and `curl` is used by the status script.

For Ubuntu or Linux Mint:

```bash
sudo apt update
sudo apt install git wireguard-tools curl
```

A working WireGuard configuration must already exist at `/etc/wireguard/wg0.conf`. **Do not commit private keys or the live configuration file to Git.**

## 2. Clone the repository

On a new computer, create the parent directory and clone the existing GitHub repository:

```bash
mkdir -p ~/GIT
cd ~/GIT
git clone git@github.com:TobbeLobbe7982/Utils.git
```

This requires GitHub SSH access to be configured. If `~/GIT/Utils` already contains the cloned repository, skip this step. Do not run `git clone` over an existing directory.

## 3. Review and install utilities

```bash
cd ~/GIT/Utils
bash -n install.sh
bash install.sh --dry-run
```

Check the proposed links before running the installation:

```bash
bash install.sh
```

The installer creates `~/bin` if necessary and links executable utilities. It does not install WireGuard itself or create the machine-specific VPN configuration.

### Directory exclusions

Edit `EXCLUDE_DIRS` near the beginning of `install.sh` to control which directory names are ignored, for example:

```bash
EXCLUDE_DIRS=(.git tests development archive Netspeed)
```

Exclusions apply to matching directory names anywhere in the repository. Previously created links are **not** automatically removed when a directory is excluded.

## 4. Make ~/bin available in Bash

Check the current search path:

```bash
printf '%s\n' "$PATH"
```

If `$HOME/bin` is missing, add it to `~/.bashrc` **once**:

```bash
printf '%s\n' 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Verify that the commands are discoverable:

```bash
command -v wireguard_start
command -v wireguard_stop
command -v wireguard_status
```

They should resolve to paths under `~/bin`.

## 5. WireGuard utilities

| Command | Purpose |
| --- | --- |
| `wireguard_start` | Start the `wg0` tunnel |
| `wireguard_stop` | Stop the `wg0` tunnel |
| `wireguard_status` | Show tunnel status, routes and public IPv4 address |

The scripts are stored in `Wireguard/`. Their source code is maintained there rather than duplicated in this README.

### Verify script permissions and links

```bash
ls -l ~/GIT/Utils/Wireguard/
ls -l ~/bin/wireguard_*
```

If a script is not executable, set its permission and rerun the installer:

```bash
chmod +x ~/GIT/Utils/Wireguard/wireguard_start
chmod +x ~/GIT/Utils/Wireguard/wireguard_stop
chmod +x ~/GIT/Utils/Wireguard/wireguard_status
cd ~/GIT/Utils
bash install.sh
```

### Run the commands

```bash
wireguard_start
wireguard_status
wireguard_stop
```

The start and stop scripts may prompt for a password through `sudo`.

### Check local routing while connected at home

With the VPN active, check the route to a device on the home LAN:

```bash
ip route get 192.168.10.201
ping -c 4 192.168.10.201
```

When the laptop is connected to `192.168.10.0/24`, the expected local interface in this setup is `wlp0s20f3`, not `wg0`.

### Check the VPN and public address

```bash
sudo wg show
ip route get 1.1.1.1
curl -4 --connect-timeout 5 --max-time 10 https://ifconfig.me
```

Compare the reported public IPv4 address with the expected VPN exit address. A working handshake alone does not prove that all internet traffic is protected. On untrusted networks, test routing and leak protection before relying on the VPN.

## 6. Update the utilities

Pull changes on another computer:

```bash
cd ~/GIT/Utils
git pull
bash install.sh --dry-run
bash install.sh
```

Existing symbolic links normally continue to point to the updated scripts.

## 7. Save local changes to GitHub

```bash
cd ~/GIT/Utils
git status
git add README.md install.sh Wireguard/
git commit -m "Update utilities and documentation"
git push
```

Only run the commit when there are changes to save. Review `git status` before committing, and never include private WireGuard keys or other secrets.

## Notes

- Run the installer as your **normal user**, not with `sudo`, so that links are created in the correct home directory.
- The installer does not remove existing links, including links to newly excluded directories.
- The example home-network address and Wi-Fi interface are specific to the laptop used when these instructions were written; adjust them on other machines.
