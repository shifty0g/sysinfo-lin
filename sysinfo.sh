#!/bin/bash

: '
Very basic script at the moment

To Do
==========
Pretty output 
add in checks for sudo
internet access check 
DNS info 

'

function get_sysinfo_old() {
    echo -e "Hostname:        \t$(cat /etc/hostname|head -1)"
    #echo -e "Date:            \t$(date)"
    echo -e "Current User:    \t$(whoami)"
    echo -e "PWD:             \t$(pwd)"
    echo -e "Current Shell in Use: \t$SHELL"
    echo -e "User ID:         \t$(id)"
    echo -e "User Home Directory: \t$HOME"
    echo -e "Operating System: \t$(hostnamectl | grep 'Operating System' | cut -d ' ' -f5-)"
    echo -e "IP Addresses:    \t$(for i in $(ifconfig | grep flags | cut -d : -f1); do echo "$i: $(ifconfig $i | grep -v inet6 | grep inet | awk {'print $2'})" | tr '\n' ' '; done)"
    echo -e "Uptime:          \t$(uptime | awk '{print $3,$4}' | sed 's/,//')"
    echo -e "Manufacturer:    \t$(cat /sys/class/dmi/id/chassis_vendor)"
    echo -e "Product Name:    \t$(cat /sys/class/dmi/id/product_name)"
    echo -e "Version:         \t$(cat /sys/class/dmi/id/product_version)"
    echo -e "Serial Number:   \t$(cat /sys/class/dmi/id/product_serial)"
    echo -e "Machine Type:    \t$(vserver=$(lscpu | grep Hypervisor | wc -l); if [ $vserver -gt 0 ]; then echo 'VM'; else echo 'Physical'; fi)"
    echo -e "Uname -a:        \t$(uname -a)"
    echo -e "Kernel:          \t$(uname -r)"
    echo -e "Architecture:    \t$(arch)"
    echo -e "Processor Name:  \t$(awk -F':' '/^model name/ {print $2}' /proc/cpuinfo | uniq | sed -e 's/^[ \t]*//')"
    echo -e "Active Users:    \t$(w -h | awk '{print $1}' | xargs | tr ' ' ', ')"

}

function get-sysinfo2() {

#!/bin/bash

# ────────────────────────────────────────────────────────────────
# sysinfo – Full Linux Host Recon / System Summary
# Inspired by your PowerShell version
# ────────────────────────────────────────────────────────────────





sysinfo() {
  # ────────────── 1. Colors / Emojis ──────────────
  RED="\e[31m"; GREEN="\e[32m"; YELLOW="\e[33m"; CYAN="\e[36m"; BOLD="\e[1m"; NC="\e[0m"
  CHECK="${GREEN}✔${NC}"; CROSS="${RED}✘${NC}"; INFO="${CYAN}ℹ${NC}"
  divider() { echo -e "${YELLOW}──────────────────────────────────────────────${NC}"; }

  # ────────────── 2. Basic Info ──────────────
  echo -e "\n${BOLD}${CYAN}▶ SYSTEM OVERVIEW${NC}"
  divider
  echo -e "Hostname:\t$(hostname)"
  echo -e "OS:\t\t$(awk -F= '/^PRETTY_NAME/{print $2}' /etc/os-release | tr -d '\"')"
  echo -e "Kernel:\t\t$(uname -r)"
  echo -e "Architecture:\t$(uname -m)"
  echo -e "Uptime:\t\t$(uptime -p | sed 's/up //')"
  echo -e "Boot Time:\t$(who -b | awk '{print $3, $4}')"
  echo -e "Current User:\t$(whoami)"
  echo -e "Shell:\t\t$SHELL"
  echo -e "Home Dir:\t$HOME"
  echo -e "Working Dir:\t$(pwd)"
  echo -e "CPU:\t\t$(awk -F: '/model name/ {print $2;exit}' /proc/cpuinfo | xargs)"
  echo -e "Cores:\t\t$(nproc)"
  echo -e "Memory:\t\t$(free -h | awk '/Mem:/ {print $2 " total, " $3 " used"}')"
  echo -e "Swap:\t\t$(free -h | awk '/Swap:/ {print $2 " total, " $3 " used"}')"
  echo -e "Machine Type:\t$( [ -f /sys/class/dmi/id/product_name ] && cat /sys/class/dmi/id/product_name || echo "Unknown")"

  # ────────────── 3. Network Info ──────────────
  echo -e "\n${BOLD}${CYAN}▶ NETWORKING${NC}"
  divider
  ip -brief addr show | awk '{printf "%-10s %-10s %s\n",$1,$2,$3}' | sed 's/^/  /'
  echo -e "\nDefault Gateway:\t$(ip route | awk '/default/ {print $3}' | head -1)"
  echo -e "DNS Servers:\t\t$(grep -E '^nameserver' /etc/resolv.conf | awk '{print $2}' | xargs)"
  echo -e "Hostname - IPs:\t\t$(hostname -I 2>/dev/null)"
  ping -c 1 8.8.8.8 &>/dev/null && echo -e "Internet Access:\t${CHECK} Yes" || echo -e "Internet Access:\t${CROSS} No"
  if command -v nmcli &>/dev/null; then
    echo -e "NetworkManager:\t\t$(nmcli -t -f STATE general show 2>/dev/null | cut -d: -f2)"
  fi

  # ────────────── 4. Users & Privileges ──────────────
  echo -e "\n${BOLD}${CYAN}▶ USER & PRIVILEGES${NC}"
  divider
  echo -e "Active Users:\t$(who | awk '{print $1}' | sort -u | xargs)"
  echo -e "Logged Users (#):\t$(who | wc -l)"
  echo -e "Groups:\t\t$(groups | tr ' ' ', ')"
  id | tr ' ' '\t'
  if [ "$EUID" -eq 0 ]; then
    echo -e "Root Privileges:\t${CHECK} Yes"
  else
    echo -e "Root Privileges:\t${CROSS} No"
    sudo -v &>/dev/null && echo -e "Sudo Available:\t${CHECK} Yes" || echo -e "Sudo Available:\t${CROSS} No"
  fi

  # ────────────── 5. OS Security & SELinux ──────────────
  echo -e "\n${BOLD}${CYAN}▶ SECURITY & PROTECTION${NC}"
  divider
  if command -v getenforce &>/dev/null; then
    echo -e "SELinux:\t$(getenforce)"
  fi
  if [ -f /etc/apparmor/status ]; then
    echo -e "AppArmor:\tEnabled ($(apparmor_status | grep profiles | head -1 | awk '{print $2}') profiles)"
  elif systemctl is-active apparmor &>/dev/null; then
    echo -e "AppArmor:\tEnabled"
  else
    echo -e "AppArmor:\tDisabled"
  fi

  echo -e "Firewall:\t$(systemctl is-active ufw 2>/dev/null || systemctl is-active firewalld 2>/dev/null || echo 'Inactive')"
  echo -e "SSH Root Login:\t$(grep -Ei '^PermitRootLogin' /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}' || echo 'default (prohibited)')"
  echo -e "Password Policy (PASS_MAX_DAYS): $(grep -E '^PASS_MAX_DAYS' /etc/login.defs | awk '{print $2}') days"

  # ────────────── 6. Services & Daemons ──────────────
  echo -e "\n${BOLD}${CYAN}▶ SERVICES & DAEMONS${NC}"
  divider
  echo -e "Enabled Services:"
  systemctl list-unit-files --state=enabled --no-pager | grep service | awk '{print "  "$1}' | head -20
  echo -e "..."
  echo -e "\nListening Ports:"
  ss -tuln | awk 'NR==1 {next} {print "  "$1" "$5}' | head -15

  # ────────────── 7. Package & Distro Info ──────────────
  echo -e "\n${BOLD}${CYAN}▶ PACKAGE MANAGEMENT${NC}"
  divider
  if command -v apt &>/dev/null; then
    echo -e "APT Packages:\t$(dpkg -l | wc -l)"
  elif command -v rpm &>/dev/null; then
    echo -e "RPM Packages:\t$(rpm -qa | wc -l)"
  fi
  echo -e "Updates Available:\t$( (apt list --upgradable 2>/dev/null || yum check-update 2>/dev/null) | grep -v Listing | wc -l)"

  # ────────────── 8. Hardware / Virtualization ──────────────
  echo -e "\n${BOLD}${CYAN}▶ HARDWARE & ENVIRONMENT${NC}"
  divider
  if systemd-detect-virt -q; then
    echo -e "Virtualization:\t$(systemd-detect-virt)"
  else
    echo -e "Virtualization:\tPhysical Machine"
  fi
  echo -e "Manufacturer:\t$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)"
  echo -e "Product Name:\t$(cat /sys/class/dmi/id/product_name 2>/dev/null)"
  echo -e "Serial Number:\t$(cat /sys/class/dmi/id/product_serial 2>/dev/null)"
  echo -e "CPU Flags:\t$(grep -m1 'flags' /proc/cpuinfo | cut -d: -f2 | tr -s ' ' | cut -c1-70)..."

  # ────────────── 9. Network & DNS Diagnostics ──────────────
  echo -e "\n${BOLD}${CYAN}▶ DNS & CONNECTIVITY${NC}"
  divider
  echo -e "Hostname Resolution:"
  getent hosts "$(hostname)" | awk '{print "  "$0}'
  echo -e "Ping Test (Google DNS):"
  ping -c 1 8.8.8.8 &>/dev/null && echo -e "  ${CHECK} Reachable" || echo -e "  ${CROSS} Not Reachable"

  # ────────────── 10. System Integrity Summary ──────────────
  echo -e "\n${BOLD}${CYAN}▶ SUMMARY${NC}"
  divider
  echo -e "Users: $(who | wc -l)\tInterfaces: $(ip -brief link | wc -l)\tPackages: $( (dpkg -l 2>/dev/null || rpm -qa 2>/dev/null) | wc -l)"
  echo -e "Date/Time: $(date)"
  #echo -e "${GREEN}✔ sysinfo completed successfully${NC}\n"
}

# Run function
sysinfo
}
function get-sysinfo3() {
  local mode="${1:---full}"
  local RED="\e[31m"; GREEN="\e[32m"; YELLOW="\e[33m"; CYAN="\e[36m"; BOLD="\e[1m"; NC="\e[0m"
  local CHECK="${GREEN}✔${NC}"; CROSS="${RED}✘${NC}"; INFO="${CYAN}ℹ${NC}"
  divider() { echo -e "${YELLOW}──────────────────────────────────────────────${NC}"; }


  #if [[ "$mode" == "--small" ]]; then
  #  echo -e "${BOLD}${CYAN}🧭 Quick System Overview${NC}"
  #  divider
  #  echo -e "📦 OS:\t\t$(awk -F= '/^PRETTY_NAME/{print $2}' /etc/os-release | tr -d '"')"
  #  echo -e "🧬 Kernel:\t$(uname -r)"
  #  echo -e "🖥️ Arch:\t$(uname -m) / $(getconf LONG_BIT)-bit"
  #  echo -e "🧠 CPU:\t\t$(awk -F: '/model name/ {print $2;exit}' /proc/cpuinfo | xargs)"
  #  echo -e "🧵 RAM:\t\t$(free -h | awk '/Mem:/ {print $2 " total, " $3 " used"}')"
  #  echo -e "🌐 IP:\t\t$(hostname -I | awk '{print $1}')"
  #  echo -e "🔐 Root:\t$( [ "$EUID" -eq 0 ] && echo "${CHECK} Yes" || echo "${CROSS} No" )"
  #  echo -e "📡 Internet:\t$( ping -c1 -W1 8.8.8.8 &>/dev/null && echo "${CHECK} Yes" || echo "${CROSS} No" )"
  #  return
  #fi
  divider
  echo -e "Hostname:        \t$(cat /etc/hostname|head -1)"
  echo -e "IP Addresses:    \t$(for i in $(ifconfig | grep flags | cut -d : -f1); do echo "$i: $(ifconfig $i | grep -v inet6 | grep inet | awk {'print $2'})" | tr '\n' ' '; done)"
  divider
  echo -e "${BOLD}${CYAN}🧭 SYSTEM OVERVIEW${NC}"
  divider
  echo -e "📦 OS:\t\t$(awk -F= '/^PRETTY_NAME/{print $2}' /etc/os-release | tr -d '"')"
  echo -e "🧬 Kernel:\t$(uname -r)"
  echo -e "🖥️ Arch:\t$(uname -m) / $(getconf LONG_BIT)-bit"
  echo -e "🧠 CPU:\t\t$(awk -F: '/model name/ {print $2;exit}' /proc/cpuinfo | xargs)"
  echo -e "🧵 RAM:\t\t$(free -h | awk '/Mem:/ {print $2 " total, " $3 " used"}')"
  echo -e "💾 Disk:\t$(df -h / | awk 'NR==2 {print $2 " total, " $3 " used"}')"
  echo -e "⏱️ Uptime:\t$(uptime -p | sed 's/up //')"
  echo -e "🔁 Boot:\t$(who -b | awk '{print $3, $4}')"
  echo -e "👤 User:\t$(whoami) / $(id -u)"
  echo -e "🏠 Home:\t$HOME"
  echo -e "📂 PWD:\t\t$(pwd)"
  echo -e "🧑‍🤝‍🧑 Active Users:\t$(who | awk '{print $1}' | sort -u | xargs)"

  echo -e "\n${BOLD}${CYAN}🌐 NETWORKING${NC}"
  divider
  ip -brief addr show | awk '{printf "  %-10s %-10s %s\n",$1,$2,$3}'
  echo -e "\n🌍 Default GW:\t$(ip route | awk '/default/ {print $3}' | head -1)"
  echo -e "🧭 DNS:\t\t$(grep -E '^nameserver' /etc/resolv.conf | awk '{print $2}' | xargs)"
  echo -e "📡 IPs:\t\t$(hostname -I | xargs)"
  ping -c1 -W1 8.8.8.8 &>/dev/null && echo -e "🌐 Internet:\t${CHECK} Reachable" || echo -e "🌐 Internet:\t${CROSS} No"
  
    # ────────────── 6. Services & Daemons ──────────────
  echo -e "\n${BOLD}${CYAN}😈 SERVICES & DAEMONS${NC}"
  divider
  echo -e "Enabled Services:"
  systemctl list-unit-files --state=enabled --no-pager | grep service | awk '{print "  "$1}' | head -20
  echo -e "..."
  echo -e "\nListening Ports:"
  ss -tuln | awk 'NR==1 {next} {print "  "$1" "$5}' | head -15

  echo -e "\n${BOLD}${CYAN}🔐 PRIVILEGES${NC}"
  divider
  echo -e "👥 Groups:\t$(groups | tr ' ' ', ')"
  echo -e "🔑 Root:\t$( [ "$EUID" -eq 0 ] && echo "${CHECK} Yes" || echo "${CROSS} No" )"
  sudo -v &>/dev/null && echo -e "🧰 Sudo:\t${CHECK} Available" || echo -e "🧰 Sudo:\t${CROSS} Not Available"


    # ────────────── Security  ──────────────
	echo -e "\n${BOLD}${CYAN}🛡️ SECURITY${NC}"
	divider

	# ─ SELinux / AppArmor
	command -v getenforce &>/dev/null && echo -e "🔐 SELinux:             $(getenforce)"
	if [ -f /etc/apparmor/status ]; then
	  echo -e "🛡️ AppArmor:            Enabled ($(apparmor_status | grep profiles | head -1 | awk '{print $2}') profiles)"
	elif systemctl is-active apparmor &>/dev/null; then
	  echo -e "🛡️ AppArmor:            Enabled"
	else
	  echo -e "🛡️ AppArmor:            Disabled"
	fi

	# ─ Firewall Services
	fw_status=$(systemctl is-active ufw 2>/dev/null || systemctl is-active firewalld 2>/dev/null)
	echo -e "🔥 Firewall Service:    ${fw_status:-Inactive}"

	# ─ SSH Root Login
	ssh_root=$(grep -Ei '^PermitRootLogin' /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}')
	echo -e "🔐 SSH Root Login:      ${ssh_root:-default (prohibited)}"

	# ─ Netfilter Tools
	for fw in iptables ip6tables arptables ebtables nft; do
	  if command -v $fw &>/dev/null; then
		rules=$($fw -L 2>/dev/null | grep -v '^Chain\|^target' | wc -l)
		printf "🧱 %-20s Installed (%s rules)\n" "$fw:" "$rules"
	  fi
	done

	# ─ Firewall Frontends
	if command -v ufw &>/dev/null; then
	  echo -e "🛡️ UFW:                 Installed"
	fi
	if command -v firewall-cmd &>/dev/null; then
	  echo -e "🛡️ Firewalld:           Installed"
	fi
	if [ -d /etc/csf ]; then
	  echo -e "🛡️ CSF:                 Installed"
	fi
	if [ -f /etc/shorewall/shorewall.conf ]; then
	  echo -e "🛡️ Shorewall:           Installed"
	fi

	# ─ Distro-level Firewalls
	if grep -qi 'ipfire' /etc/os-release; then
	  echo -e "🧱 IPFire Distro:       Detected"
	fi
	if grep -qi 'openwrt' /etc/os-release; then
	  echo -e "🧱 OpenWrt Distro:      Detected"
	fi

	# ─ Auditd
	if command -v auditctl &>/dev/null; then
	  audit_status=$(auditctl -s | awk -F: '/enabled/ {print ($2 ~ /1/) ? "Enabled" : "Disabled"}')
	  echo -e "📋 Auditd:              $audit_status"
	fi

	# ─ Password Policy
	max_days=$(grep -E '^PASS_MAX_DAYS' /etc/login.defs | awk '{print $2}')
	min_days=$(grep -E '^PASS_MIN_DAYS' /etc/login.defs | awk '{print $2}')
	warn_age=$(grep -E '^PASS_WARN_AGE' /etc/login.defs | awk '{print $2}')
	echo -e "🔑 Password Policy:     Max: ${max_days:-unset}, Min: ${min_days:-unset}, Warn: ${warn_age:-unset}"

	# ─ Kernel Hardening
	aslr=$(cat /proc/sys/kernel/randomize_va_space 2>/dev/null)
	core_dump=$(cat /proc/sys/kernel/core_pattern 2>/dev/null)
	exec_shield=$(sysctl -n kernel.exec-shield 2>/dev/null 2>/dev/null || echo "Not supported")

	echo -e "🧬 ASLR:                $( [[ "$aslr" =~ [12] ]] && echo "${CHECK} Enabled" || echo "${CROSS} Disabled" )"
	echo -e "🧨 Core Dumps:          $( [[ "$core_dump" =~ ^\| ]] && echo "${CROSS} Piped (disabled)" || echo "${CHECK} Enabled" )"
	echo -e "🚫 ExecShield:          $exec_shield"






echo -e "\n${BOLD}${CYAN}🔓 PRIVESC & HARDENING${NC}"
divider

## ─ SUID Binaries (Top Offenders)
#echo -e "🔓 SUID Binaries (10s check):"
#timeout 10 find / -perm -4000 -type f 2>/dev/null | grep -E '/(bash|sh|dash|nmap|find|perl|python|awk|vim|less|more|nano|cp|mv|tar|rsync|scp|nc|netcat|busybox)$' | sed 's/^/  /' | head -5 || echo -e "  None found"
#
# ─ Writable passwd/shadow
[ -w /etc/passwd ] && echo -e "⚠️ /etc/passwd:         Writable" || echo -e "✅ /etc/passwd:         Secure"
[ -w /etc/shadow ] && echo -e "⚠️ /etc/shadow:         Writable" || echo -e "✅ /etc/shadow:         Secure"
#
## ─ World-Writable in PATH
#echo -e "🧰 Writable in \$PATH: (10s check)"
#timeout 10 find $(echo $PATH | tr ':' ' ') -type f -perm -0002 2>/dev/null | sed 's/^/  /' | head -5 || echo -e "  None found"
#
# ─ Root shell with no TTY
if [ "$(id -u)" -eq 0 ] && ! tty &>/dev/null; then
  echo -e "⚠️ Root Shell:          No TTY (likely escalated)"
fi

# ─ GRUB Hardening
if grep -q '^set superusers=' /boot/grub*/grub.cfg 2>/dev/null; then
  echo -e "🔐 GRUB Password:       ✔ Configured"
else
  echo -e "🔐 GRUB Password:       ✘ Not set"
fi

# ─ Single-User Mode
if grep -q 'single' /proc/cmdline; then
  echo -e "🚪 Boot Mode:           ⚠️ Single-user mode active ($(grep 'single' /proc/cmdline | head -1))"
else
  echo -e "🚪 Boot Mode:           Normal "
fi

# ─ IPv6 Exposure
if [ "$(cat /proc/sys/net/ipv6/conf/all/disable_ipv6 2>/dev/null)" = "0" ]; then
  echo -e "🌍 IPv6:                ✔ Enabled"
else
  echo -e "🌍 IPv6:                ✘ Disabled"
fi

# ─ Listening Services (non-loopback)
echo -e "📡 Listening Services:"
ss -tuln | awk '$5 !~ /127\.0\.0\.1|::1/ && NR>1 {print "  "$1" "$5}' | head -5 || echo -e "  None"

# ─ Scheduled Tasks
echo -e "⏱️ Cron Jobs:"
crontab -l 2>/dev/null | sed 's/^/  /' || echo -e "  (none)"
find /etc/cron* -type f 2>/dev/null | sed 's/^/  /' | head -5

# ─ Temp Abuse
echo -e "🧼 Temp Directories:"
ls -ld /tmp /var/tmp | sed 's/^/  /'

# ─ Writable Mounts
echo -e "🧱 Writable Mounts:"
mount | grep ' rw' | awk '{print "  "$1" on "$3}' | head -5

# ─ History Files
echo -e "📜 Bash History Files:"
find /home -name '*.bash_history' 2>/dev/null | sed 's/^/  /' | head -5

echo -e "\n${BOLD}${CYAN}🌐 PROXY${NC}"
divider
echo -e "\n🌐 Proxy Check (Environment):\n"
env_proxies=$(env | grep -iE '^(http|https|ftp|no|all)_proxy=')
[ -n "$env_proxies" ] && echo "$env_proxies" | sed 's/^/  • /' || echo "  ❌ Not configured."

echo -e "\n⚙️ CONFIG FILES (System-Wide):\n"
FILE_CONFIGS="/etc/{environment,profile,bash.bashrc,apt/apt.conf,yum.conf,dnf/dnf.conf}"
grep -iE '^\s*(export\s+(http|https|ftp|no|all)_proxy|Acquire::Http::Proxy|Proxy)=.*' $FILE_CONFIGS 2>/dev/null | \
    grep -v '^\s*#' | sed 's/^\(.*\):/  📄 \1: /' || echo "  ❌ Not configured."



  echo -e "\n${BOLD}${CYAN}📦 PACKAGES${NC}"
  divider
  if command -v apt &>/dev/null; then
    echo -e "📦 APT:\t\t$(dpkg -l | wc -l) packages"
    echo -e "⬆️ Updates:\t$(apt list --upgradable 2>/dev/null | grep -v Listing | wc -l)"
    echo -e "🧬 Distro Family:\tDebian-based"
  elif command -v rpm &>/dev/null; then
    echo -e "📦 RPM:\t\t$(rpm -qa | wc -l) packages"
    echo -e "⬆️ Updates:\t$(yum check-update 2>/dev/null | wc -l)"
    echo -e "🧬 Distro Family:\tRHEL-based"
  elif grep -qi 'arch' /etc/os-release; then
    echo -e "🧬 Distro Family:\tArch-based"
  elif grep -qi 'suse' /etc/os-release; then
    echo -e "🧬 Distro Family:\tSUSE-based"
  else
    echo -e "🧬 Distro Family:\tUnknown"
  fi

  echo -e "\n${BOLD}${CYAN}🧭 ENVIRONMENT${NC}"
  divider
  echo -e "🏭 Virtualization:\t$(systemd-detect-virt || echo 'Physical')"
  echo -e "🏢 Manufacturer:\t$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)"
  echo -e "🖥️ Product:\t\t$(cat /sys/class/dmi/id/product_name 2>/dev/null)"
  echo -e "🔢 Serial:\t\t$(cat /sys/class/dmi/id/product_serial 2>/dev/null)"
  echo -e "⏰ Timezone:\t\t$(timedatectl | grep 'Time zone' | awk '{print $3, $4}')"
  echo -e "🕒 NTP Sync:\t\t$(timedatectl show -p NTPSynchronized | cut -d= -f2)"

  echo -e "\n${BOLD}${CYAN}🧰 MODULES & FILESYSTEM${NC}"
  divider
  echo -e "📦 Loaded Modules:\t$(lsmod | wc -l)"
  echo -e "🧰 Top Modules:\n$(lsmod | head -5 | awk '{print "  "$1" ("$3" uses)"}')"
  echo -e "🗂️ Mounted FS:\t\t$(mount | grep '^/' | wc -l) volumes"
  echo -e "🧱 Filesystems:\n$(df -hT | awk 'NR==1 || /^\/.*/ {printf "  %-20s %-8s %-8s %-8s %-8s %-8s\n", $1, $2, $3, $4, $5, $7}')"

  echo -e "\n${BOLD}${CYAN}📈 PERFORMANCE${NC}"
  divider
  echo -e "📊 Load Avg:\t\t$(uptime | awk -F'load average:' '{print $2}' | xargs)"
  echo -e "📈 Top CPU Proc:\t$(ps -eo pid,comm,%cpu --sort=-%cpu | head -2 | tail -1)"
  echo -e "📉 Top RAM Proc:\t$(ps -eo pid,comm,%mem --sort=-%mem | head -2 | tail -1)"

  echo -e "\n${BOLD}${CYAN}⏱️ SCHEDULING${NC}"
  divider
  echo -e "⏱️ Cron Jobs:\t\t$(find /etc/cron* -type f | wc -l) files"
  echo -e "🧑 User Crontab:\n$(crontab -l 2>/dev/null | sed 's/^/  /' || echo '  (none)')"

  echo -e "\n${BOLD}${CYAN}🧼 DISK HEALTH${NC}"
  divider
  if command -v smartctl &>/dev/null; then
    echo -e "🧼 SMART Status:\t$(smartctl -H /dev/sda | grep 'SMART overall-health' | awk -F: '{print $2}' | xargs)"
  else
    echo -e "🧼 SMART Status:\t${INFO} smartctl not available"
  fi

  echo -e "\n${BOLD}${CYAN}🧱 STORAGE LAYOUT${NC}"
  divider
  if command -v lsblk &>/dev/null; then
    echo -e "🧱 LVM Volumes:\t\t$(lsblk -o NAME,TYPE | grep 'lvm' | wc -l)"
  fi
  if command -v mdadm &>/dev/null; then
    echo -e "🧱 RAID Devices:\t$(mdadm --detail --scan | wc -l)"
  fi

  echo -e "\n${BOLD}${CYAN}🔐 ACCESS LOGS${NC}"
  divider
  echo -e "🔐 SSH Sessions:\t$(who | grep 'pts/' | wc -l)"
  echo -e "📜 Last Login:\t\t$(last -n 1 -R | head -1)"

  echo -e "\n${BOLD}${CYAN}📊 SUMMARY${NC}"
	divider
	echo "" 
	echo -e "📦 $(awk -F= '/^PRETTY_NAME/{print $2}' /etc/os-release | tr -d '"') \t🧬 $(uname -r) \t🖥️ $(uname -m) / $(getconf LONG_BIT)-bit"
	echo -e "🌐 IP: $(hostname -I | awk '{print $1}') \t📡 Internet:$( ping -c1 -W1 8.8.8.8 &>/dev/null && echo "${CHECK} Yes" || echo "${CROSS} No" )"
	echo -e "👥 Users: $(who | wc -l)\t🌐 $(ip -brief link | wc -l)Interfaces \t📦 Packages: $( (dpkg -l 2>/dev/null || rpm -qa 2>/dev/null) | wc -l)"
	echo -e "📅 Date/Time: $(date)"
    divider
  }


#get_sysinfo_old
#get-sysinfo2

# AI version
get-sysinfo3 --full
