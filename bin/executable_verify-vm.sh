#!/bin/bash
# Run on the VM after a reboot or power test:  bash ~/bin/verify-vm.sh
echo "Booted at: $(uptime -s)"
for s in ssh netbird docker cron qemu-guest-agent; do
    echo "$s: $(systemctl is-active $s)"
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
