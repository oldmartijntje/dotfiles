# Root partition (/) is full

The archinstall layout gives `/` only ~46 GB. `/home` has the rest.

## Check what's using it

```bash
df -h / /home
sudo du -xh --max-depth=1 / | sort -h | tail
du -sh /var/cache/pacman/pkg /var/lib/flatpak /var/log/journal
```

The usual causes:

| Path                    | Why it grows                                          |
|-------------------------|-------------------------------------------------------|
| /var/cache/pacman/pkg   | pacman keeps every package version ever downloaded    |
| /var/lib/flatpak        | system-wide flatpaks and old, unused runtimes         |
| /var/log/journal        | systemd logs (normally small)                         |

## Free space now

```bash
sudo pacman -S pacman-contrib   # provides paccache
sudo paccache -rk1              # keep only the latest version of each package
sudo paccache -ruk0             # drop cached versions of uninstalled packages
flatpak uninstall --unused      # remove runtimes no app uses
sudo journalctl --vacuum-size=200M
```

## Stop it from coming back

```bash
sudo systemctl enable --now paccache.timer   # weekly cache clean, keeps 3 versions
```

Optional: install flatpaks per user, so they live in `~/.local/share/flatpak` on /home:

```bash
flatpak install --user flathub <app>
flatpak uninstall --system <app>
```
