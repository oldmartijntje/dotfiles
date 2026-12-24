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

### Move all system flatpaks to user

```bash
flatpak list --app --system --columns=application   # see what's system-wide
```

```bash
for app in $(flatpak list --app --system --columns=application); do
  echo "=== $app ==="
  flatpak install --user -y flathub "$app" && flatpak uninstall --system -y "$app"
done
# give every app (incl. ones that were already --user) its own runtime before removing system ones
for app in $(flatpak list --app --user --columns=application); do
  flatpak install --user -y flathub "$(flatpak info --user "$app" | awk '/Runtime:/{print $2}')"
done
sudo flatpak uninstall --system --unused -y
```

- Each app is installed for the user first. The system copy is removed only if that worked.
- **Don't skip the runtime loop.** A user app uses a matching system runtime if there is one, instead of installing its own. `--system --unused` only checks system apps, so it removes those runtimes and breaks the user apps with `error: runtime/... not installed`. If that already happened, run the runtime loop to fix it.
- The last line removes the system runtimes nothing uses anymore. That's where most of the space comes back.
- App data in `~/.var/app/<id>` is kept, because `uninstall` only deletes it with `--delete-data`.
- Flatseal permission changes in `~/.local/share/flatpak/overrides` apply to user installs too. Check `/var/lib/flatpak/overrides` first: system-level overrides there are not carried over.
- Assumes every app comes from the `flathub` remote. Check with `flatpak list --app --system --columns=application,origin`.
- Log out and back in if the menu entries don't point to the user installs.
