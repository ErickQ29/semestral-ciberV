# ToadSec Linux

A Debian-based cybersecurity distribution built with `live-build`, featuring a curated set of penetration testing, forensics, and network analysis tools on top of a GNOME desktop.

## Overview

ToadSec Linux is a custom Debian 13 (trixie) distribution designed for cybersecurity coursework and practice. It ships with a GNOME desktop environment, frog-themed branding, and a package list focused on network reconnaissance, exploitation, forensics, and system hardening.

The distro is built entirely from a `live-build` recipe, producing a bootable live/installable ISO with Debian's native `debian-installer` for the install process (no third-party installer frontend).

- **Base**: Debian 13 (trixie)
- **Hostname**: `toadsec`
- **Desktop Environment**: GNOME (`task-gnome-desktop`) with GDM3 as the display manager
- **Branding**: Frog logo, dark theme, custom wallpaper and login screen background
- **Build system**: `live-build`

## Features

- Full GNOME desktop environment out of the box
- Custom ASCII branding on login via `fastfetch` (rendered with the `pagga` font through `toilet`)
- Custom `/etc/os-release` identifying the system as ToadSec Linux while retaining Debian ID compatibility for package repositories
- Custom GRUB distributor branding
- Custom desktop wallpaper and GDM login screen background, applied via `dconf` overrides
- Curated cybersecurity tool package list, installed at build time

## Included Tools

ToadSec Linux ships with the following tools pre-installed:

**Network reconnaissance & analysis**
`nmap`, `whois`, `dnsutils`, `wireshark`, `tcpdump`, `netcat`

**Web application testing**
`sqlmap`, `gobuster`

**Forensics**
`autopsy`, `sleuthkit`, `binwalk`, `foremost`

**System hardening & intrusion detection**
`fail2ban`, `chkrootkit`, `rkhunter`, `lynis`, `openscap-scanner`

**Exploitation**
Metasploit Framework (installed via the official `msfinstall` script during the build process, not from Debian repos)

**Infrastructure & utilities**
`docker`, `wireguard`, `fastfetch`, `kitty`

## Building from Source

### Requirements

- A Debian or Debian-based build host with `live-build` installed
- Root or sudo access on the build machine
- Sufficient disk space for the build chroot and resulting ISO (recommended: 15+ GB free)

### Build Steps

1. Clone or set up the `live-build` recipe directory (`toadsec-iso/`).
2. Review `config/package-lists/toadsec.list.chroot` to confirm the package list matches what you want in the image.
3. Run the build:
   ```
   sudo lb clean
   sudo lb build
   ```
4. On success, `live-build` produces a bootable `.hybrid.iso` in the project root.

### Repository Structure

```
toadsec-iso/
├── config/
│   ├── package-lists/
│   │   └── toadsec.list.chroot          # Package list installed into the image
│   ├── includes.chroot_after_packages/  # Files copied into the image after package install
│   │   └── etc/
│   │       ├── motd                     # Custom ASCII branding (toilet, pagga font)
│   │       ├── os-release                # ToadSec Linux identity, Debian-compatible ID
│   │       ├── default/grub              # GRUB_DISTRIBUTOR override
│   │       ├── dconf/db/local.d/         # GNOME wallpaper override
│   │       ├── dconf/profile/user
│   │       ├── gdm3/greeter.dconf-defaults  # GDM login background
│   │       └── sudoers.d/toadsec-ufw     # NOPASSWD rule for ufw status (fastfetch)
│   ├── includes.installer/
│   │   └── preseed.cfg                   # Debconf preseeding for the installer
│   └── hooks/normal/
│       ├── 9100-metasploit.hook.chroot   # Installs Metasploit via official installer
│       └── 9200-dconf-update.hook.chroot # Compiles dconf overrides into the image
```

## Design Notes

- GNOME was chosen as the desktop environment after KDE with SDDM and the Calamares installer were dropped due to repeated branding failures caused by Calamares module timing issues.
- The install process uses Debian's native `debian-installer` rather than Calamares.
- The Debian `ID` field in `/etc/os-release` is intentionally kept as `debian` (rather than a custom ID) to preserve compatibility with Debian package repositories, while `NAME` is set to "ToadSec Linux" for display purposes.
- A `dconf update` hook runs during the build to ensure dconf overrides (wallpaper, GNOME settings) are actually compiled into the image database, since dropping override files alone is not sufficient.

## Known Issues

- `fastfetch`'s firewall status line invokes `sudo ufw status`, which currently prompts for a password on a fresh install. This is because `debian-installer` does not automatically add the created user to the `sudo` group (unlike Calamares, which did this automatically). A preseed line such as `d-i passwd/user-default-groups string sudo`, or a manual `usermod` step post-install, is needed to fix this.
- The boot menu's large header text ("Debian GNU/Linux") is sourced from a hardcoded `_PROJECT` variable inside `/usr/lib/live/build/binary_syslinux` on the build machine itself, not from the recipe. Changing it requires editing that file directly on the build host and is not portable — it needs to be redone on any new build machine or after reinstalling `live-build`.

## Attribution

ToadSec Linux began as a joke rice request from classmates and a cybersecurity professor, inspired by "Hannah Montana Linux"-style themed distros, built for an unnamed security group/brand.

## License

Built on Debian GNU/Linux. Refer to individual package licenses for included software. Custom branding assets (wallpapers, logo) are original to this project.
