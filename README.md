# Sysinfo-lin

System Info heads up display for linux

ive tried to get this to work on as many common linux distrosy 



# Useage

download
chmod 
run 


# Output Example 

```
/sysinfo.sh
──────────────────────────────────────────────
Hostname:               name1
IP Addresses:           docker0: 172.17.0.1 eth0: XX eth1: TT lo: 127.0.0.1
──────────────────────────────────────────────
🧭 SYSTEM OVERVIEW
──────────────────────────────────────────────
📦 OS:          Kali GNU/Linux Rolling
🧬 Kernel:      6.11.2-amd64
🖥️ Arch:        x86_64 / 64-bit
🧠 CPU:         10th Gen Intel(R) Core(TM) i7-12900HK
🧵 RAM:         1.2Gi total, 563Mi used
💾 Disk:        78G total, 78G used
⏱️ Uptime:      2 days, 17 hours, 29 minutes
🔁 Boot:        2025-10-19 15:23
👤 User:        root / 0
🏠 Home:        /root
📂 PWD:         /home/kali
🧑‍🤝‍🧑 Active Users:

🌐 NETWORKING
──────────────────────────────────────────────
  lo         UNKNOWN    127.0.0.1/8
  eth0       UP         xx/24
  eth1       UP         xx/24
  docker0    DOWN       172.17.0.1/16

🌍 Default GW:  192.168.0.1
🧭 DNS:         8.8.8.8
📡 IPs:         xx
🌐 Internet:    ✔ Reachable

😈 SERVICES & DAEMONS
──────────────────────────────────────────────
Enabled Services:
  accounts-daemon.service
  awsvpnclient.service
  console-setup.service
  cron.service
  docker.service
  e2scrub_reap.service
  getty@.service
  grub-install-devices.service
  haveged.service
  keyboard-setup.service
  lightdm.service
  ModemManager.service
  networking.service
  NetworkManager-dispatcher.service
  NetworkManager-wait-online.service
  NetworkManager.service
  pwndrop.service
  regenerate-ssh-host-keys.service
  smartmontools.service
  ssh.service
...

Listening Ports:
  udp *:53
  tcp 0.0.0.0:22
  tcp [::1]:3350
  tcp *:443
  tcp *:80
  tcp [::]:22

🔐 PRIVILEGES
──────────────────────────────────────────────
👥 Groups:      root
🔑 Root:        ✔ Yes
🧰 Sudo:        ✔ Available

🛡️ SECURITY
──────────────────────────────────────────────
🛡️ AppArmor:            Disabled
🔥 Firewall Service:    inactive
inactive
🔐 SSH Root Login:      default (prohibited)
🧱 iptables:            Installed (17 rules)
🧱 ip6tables:           Installed (12 rules)
🧱 arptables:           Installed (1 rules)
🧱 ebtables:            Installed (7 rules)
🧱 nft:                 Installed (0 rules)
🔑 Password Policy:     Max: 99999, Min: 0, Warn: 7
🧬 ASLR:                ✔ Enabled
🧨 Core Dumps:          ✔ Enabled
🚫 ExecShield:          Not supported

🔓 PRIVESC & HARDENING
──────────────────────────────────────────────
⚠️ /etc/passwd:         Writable
⚠️ /etc/shadow:         Writable
🔐 GRUB Password:       ✘ Not set
🚪 Boot Mode:           Normal
🌍 IPv6:                ✔ Enabled
📡 Listening Services:
  udp *:53
  tcp 0.0.0.0:22
  tcp *:443
  tcp *:80
  tcp [::]:22
⏱️ Cron Jobs:
  /etc/cron.d/john
  /etc/cron.d/ntpsec
  /etc/cron.d/.placeholder
  /etc/cron.d/sysstat
  /etc/cron.d/e2scrub_all
🧼 Temp Directories:
  drwxrwxrwt 14 root root  700 Oct 23 15:09 /tmp
  drwxrwxrwt  3 root root 4096 Oct 23 15:09 /var/tmp
🧱 Writable Mounts:
📜 Bash History Files:
  /home/kali/.bash_history

🌐 PROXY
──────────────────────────────────────────────

🌐 Proxy Check (Environment):

  ❌ Not configured.

⚙️ CONFIG FILES (System-Wide):


📦 PACKAGES
──────────────────────────────────────────────
📦 APT:         2982 packages
⬆️ Updates:     1933
🧬 Distro Family:       Debian-based

🧭 ENVIRONMENT
──────────────────────────────────────────────
🏭 Virtualization:      microsoft
🏢 Manufacturer:        Microsoft Corporation
🖥️ Product:             Virtual Machine
🔢 Serial:              x
⏰ Timezone:            Europe/London (BST,
🕒 NTP Sync:            yes

🧰 MODULES & FILESYSTEM
──────────────────────────────────────────────
📦 Loaded Modules:      107
🧰 Top Modules:
  Module (Used uses)
  dm_mod (0 uses)
  tls (0 uses)
  tcp_diag (0 uses)
  udp_diag (0 uses)
🗂️ Mounted FS:          3 volumes
🧱 Filesystems:
  Filesystem           Type     Size     Used     Avail    Mounted
  /dev/sda2            ext4     78G      78G      0        /
  /dev/sda1            vfat     488M     296K     487M     /boot/efi

📈 PERFORMANCE
──────────────────────────────────────────────
📊 Load Avg:            0.00, 0.00, 0.00
📈 Top CPU Proc:        1785743 systemd-timedat 14.2
📉 Top RAM Proc:           1061 dockerd          1.7

⏱️ SCHEDULING
──────────────────────────────────────────────
⏱️ Cron Jobs:           20 files
🧑 User Crontab:


🧼 DISK HEALTH
──────────────────────────────────────────────
🧼 SMART Status:

🧱 STORAGE LAYOUT
──────────────────────────────────────────────
🧱 LVM Volumes:         0

🔐 ACCESS LOGS
──────────────────────────────────────────────
🔐 SSH Sessions:        0
📜 Last Login:          root     pts/1        Thu Oct 23 14:00 - still logged in

📊 SUMMARY
──────────────────────────────────────────────

📦 Kali GNU/Linux Rolling       🧬 6.11.2-amd64         🖥️ x86_64 / 64-bit
🌐 IP: 192.168.0.55     📡 Internet:✔ Yes
👥 Users: 0     🌐 4Interfaces  📦 Packages: 2982
📅 Date/Time: Thu Oct 23 03:10:01 PM BST 2025
──────────────────────────────────────────────
```
