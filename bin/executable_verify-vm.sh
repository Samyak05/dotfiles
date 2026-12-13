#!/bin/bash
# Run on the VM after a reboot or power test:  bash ~/bin/verify-vm.sh
echo "Booted at: $(date -d "-$(cut -d. -f1 /proc/uptime) seconds" '+%F %T')"

# Unit names differ between distros (ssh or sshd, cron or crond or cronie):
# check the first one that exists under its own name.
unit() {
    for u in "$@"; do
        if [ "$(systemctl show -p LoadState --value "$u.service")" = loaded ] &&
           [ "$(systemctl show -p Id --value "$u.service")" = "$u.service" ]; then
            echo "$u"; return
        fi
    done
    echo "$1"
}
for s in "ssh sshd" netbird docker "cron crond cronie" qemu-guest-agent; do
    u=$(unit $s)
    echo "$u: $(systemctl is-active "$u")"
done
for s in syncthing herdr claude-rc; do
    echo "$s: $(systemctl --user is-active $s)"
done
echo "sleep.target: $(systemctl is-enabled sleep.target)  (want: masked)"
echo "linger: $(loginctl show-user "$USER" -p Linger --value)  (want: yes)"
echo "docker group: $(id -nG | grep -qw docker && echo yes || echo 'NO, reboot')"
echo "notes backup cron: $(crontab -l 2>/dev/null | grep -q backup-notes.sh && echo yes || echo NO)"
ip -4 -br addr show scope global | grep -vE '^(docker|br-)'
netbird status | grep -E 'Management|Signal|NetBird IP:'
systemctl --failed --no-legend
