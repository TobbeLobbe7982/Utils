Create "Utilities" to run from command line

Create folder in GIT

mkdir ~/GIT/Utils

Create folder for Wireguard
mkdir ~/GIT/Utils/Wireguard

Add script for the program
nano ~/GIT/Utils/Wireguard/wireguard_status

Paste code:
#!/bin/bash

# WireGuard Status
# Interface: wg0

INTERFACE="wg0"

echo "========================================"
echo "         WireGuard Status"
echo "========================================"
echo

# Kontrollera om interfacet finns
if ! ip link show "$INTERFACE" &>/dev/null; then
    echo "Status: INAKTIV"
    echo
    echo "Starta med: wireguard_up"
    exit 0
fi

echo "Status: AKTIV"
echo

# Visa VPN-adress
echo "VPN-adress:"
ip -4 addr show "$INTERFACE" | grep inet
echo

# Visa WireGuard-information
echo "WireGuard-information:"
sudo wg show "$INTERFACE"
echo

# Visa routing till lokala nätverket
echo "Routing till hemnätverket:"
ip route get 192.168.10.201
echo

# Visa routing till internet
echo "Routing till internet:"
ip route get 1.1.1.1
echo

# Kontrollera publik IP-adress
echo "Publik IPv4-adress:"
curl -4 --connect-timeout 5 --max-time 10 -s https://ifconfig.me
echo
echo

echo "========================================"

# Make the routines executable
chmod +x ~/GIT/Utils/Wireguard/wireguard_start
chmod +x ~/GIT/Utils/Wireguard/wireguard_stop
chmod +x ~/GIT/Utils/Wireguard/wireguard_status

# Create folder for links 
mkdir -p ~/bin

# Create links in bin folder
ln -s ~/GIT/Utils/Wireguard/wireguard_start ~/bin/wireguard_start
ln -s ~/GIT/Utils/Wireguard/wireguard_stop ~/bin/wireguard_stop
ln -s ~/GIT/Utils/Wireguard/wireguard_status ~/bin/wireguard_status

# Add folder bin to path
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc

# Activate changes
source ~/.bashrc

# Verify
command -v wireguard_status
