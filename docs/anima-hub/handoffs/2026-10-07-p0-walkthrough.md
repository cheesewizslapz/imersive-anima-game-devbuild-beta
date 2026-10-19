# P0 walkthrough: the server safety checks, then the clean reinstall

> **DONE: P0 passed, Oct 8, 2026, about 12:42 am Saskatchewan time.** Every item ticked except item 3 (old keys) and item 1's cloud copy, both dropped by Tyler with the risk accepted (decision log). The server is a fresh Ubuntu 24.04.5 LTS, key-only, with the firewall and fail2ban on, restarted and checked; the VNC back door works and the host fingerprint matched. Full record: claude/status-ledger.md, history for Oct 7 and Oct 8. This file now waits to be archived (build chat).
>
> **Lessons for the next reinstall:**
> - **Two addresses.** Contabo's VNC console has its own address and port (from the panel's VNC info, typed into UltraVNC as `address::port`); SSH uses the server's own address. Label both in Bitwarden.
> - **Caps Lock in VNC.** If a VNC login fails, look for "Hint: Caps Lock on". VNC's Caps Lock can be out of sync with the keyboard; toggle it inside the VNC window until `root` typed at `login:` shows lowercase.
> - **No paste in VNC.** Use a root password of lowercase letters and numbers only (no y or z). Set it from the PC over the key login with the `passwd` tool, where pasting works.
> - **Git Bash pasting.** Ctrl+V doesn't paste; Shift+Insert or right-click does. Avoid `<placeholders>` in commands (bash reads `<` and `>`); use a `read -p` prompt instead.
> - **The SSH key on reinstall.** Contabo's "add and store" key option rejected the key; "Enter an SSH-Key just for this installation" with the whole public line (no line break) worked, and it landed on root.

*Written Oct 7, about 2:30 am; items 3 and 9 updated about 1:50 pm; item 1's lock-check wording fixed about 8:40 pm; item 3 marked dropped (Tyler, about 9:47 pm). An allowed exception to the one-handoff rule while P0 is in progress (decision log, Oct 7 ~1:50 pm); archived when P0 passes. For Tyler, to do in order when he has about 2 hours. Every command block is labelled with the window it goes in. `<SERVER_IP>` means the server's address from Bitwarden: type it in yourself, never into a doc or chat.*

**Why P0 exists:** the wipe erases everything on the server's disk. These checks prove there's a good copy of the old data, that you can get into every account without the laptop, and that the emergency back door works, before anything is erased. If a check fails, stop: no wipe.

**Windows:** "PC window" means **Git Bash** (Start menu, type Git Bash). "Server window" means the window you get after logging into the server.

---

## 1. The old data copy, checked twice (about 25 minutes left)

**Already done tonight by Claude (read-only, on your PC):**
- The copy is `Downloads\Claude outputs\oldserver-backup-20261002.tar.gz` (about 790 MB).
- Its fingerprint (a code that changes if even one byte changes) matches the one the server recorded on Oct 2. ✅
- A test restore into a scratch folder worked: 1,493 files came out, and **every one matches the server's own file list from Oct 2**. ✅ (The scratch copy was deleted afterwards.)
- 8 files on the server's list are not in the copy. All 8 are secret-type files: settings files that held keys, the key-files list, a settings file for one service, and one old archive. That matches the Oct 2 rule that keys stay out of backups (see item 4).

**Left for you: the second, locked copy on a cloud drive.** This makes a password-locked copy with GnuPG, a locking tool that comes with Git Bash, so nothing needs installing.
1. In Bitwarden, make a new password (the generator, 25+ characters) and save it as a login named **Old server backup lock**.
2. **PC window:**
```
cd ~/Downloads/"Claude outputs" && gpg --pinentry-mode loopback --symmetric --cipher-algo AES256 --output oldserver-backup-20261002.tar.gz.gpg oldserver-backup-20261002.tar.gz && echo "--- lock check: the long line after this must START with 003cff57e22008d89f6144c8e5ee60b6e0413a759722cc2ff1972821615c37f4" && gpg --pinentry-mode loopback --decrypt oldserver-backup-20261002.tar.gz.gpg | sha256sum && sha256sum oldserver-backup-20261002.tar.gz.gpg
```
   It asks for the password twice to lock, then once more to test-unlock. *Tip:* after the "lock check" line, the next long line (it ends in a dash, `-`) must start with exactly the number shown in the "lock check" line. gpg may print a line or two of its own notes first; skip those. That proves the locked copy opens back into the exact original. The last line is the locked file's own fingerprint: write its first 8 characters on your paper sheet.
3. Upload `oldserver-backup-20261002.tar.gz.gpg` (not the unlocked one) to Google Drive: drive.google.com → **New → File upload**. It takes a few minutes.
4. Tick item 1. *If the numbers don't match, stop and tell Claude: no wipe.*

*Optional extra (10 minutes):* a fresh read-only check on the server that nothing changed since Oct 2. The old programs were shut down Sep 30, so this is belt-and-braces. Ask Claude for the block when you're logged in.

## 2. Two-step sign-in (5 minutes left)
Done tonight: Gmail (passkeys, recovery email and phone) and the Bitwarden recovery code on paper.
Left: in Bitwarden, **Settings → Security → Two-step login → Authenticator app → Manage**, scan the QR code with an authenticator app on your phone, and type the 6-digit code. Also set **Vault timeout** to about 5 minutes with the action **Lock**, and check your phone has a screen lock.

## 3. The 7 old keys (dropped from the wipe gate)
You kept this check at about 2:48 pm Oct 7, then dropped it during P0 at about 9:47 pm, risk accepted (decision log): the wipe removes every copy on the server, and the only leftover risk is an unrevoked key being used on its own outside service. Revoking the rest stays on your own list for when you like; tick them in your Bitwarden key-names note as you go.
*Tip:* never paste a key, or which company it belongs to, into a chat or a doc.

## 4. Excluded-secrets list (5 minutes)
A Bitwarden secure note named **Excluded secrets**, also copied onto paper, saying:
- The old server backup left out its settings files that held keys, the key-files list and one old archive, on purpose.
- **Replacement:** none needed. The old programs are retired. Anima makes its own new keys from step 2 on, and each new key goes into Bitwarden the day it's made.

## 5. Account and renewal list (10 minutes)
A Bitwarden secure note named **Accounts and renewals**, one line each: account, how it's paid (card's last 4 digits only), renewal date, the card's expiry month.
Start with: Contabo (billing on the 26th; reminder on the 23rd is already in your calendar), GitHub, Claude, ChatGPT, Bitwarden, Google. Later parts add Backblaze, Healthchecks.io and Tailscale when you sign up for them.
Also: log into Contabo's site, check which email address it has on file, and make sure that's an inbox you read.

## 6. The "laptop lost" drill (15 minutes)
Pretend the laptop is gone. Using only your **phone and the paper sheet**:
1. Log into Bitwarden (master password from paper, plus the authenticator code).
2. Log into Gmail.
3. Log into Contabo's customer panel (login from Bitwarden).
If any one fails, stop and tell Claude. That account needs a recovery path before the wipe.

## 7. Contabo's own backup (5 minutes)
In Contabo's customer panel, open your server and look for **Auto Backup** (sometimes listed under backups or snapshots). Check there's a backup from the last day or two. Leave Auto Backup **on**; it stays on until P8's own backups have passed. *No recent backup? Stop: no wipe.*

## 8. Back door check, then the reinstall (30 minutes)
**8a. The back door.** In Contabo's panel, open the **VNC** details for your server and connect with your VNC viewer (you tested this on Oct 2). You should see a login prompt. *If VNC doesn't work, stop: no wipe.*

**8b. A brand-new login key** (the old one isn't reused). **PC window:**
```
ssh-keygen -t ed25519 -a 100 -C "anima server login" -f ~/.ssh/anima_server && cat ~/.ssh/anima_server.pub
```
It asks for a passphrase (save it in Bitwarden as **Anima server login key**). The last line it prints, starting `ssh-ed25519`, is the **public half**. That's the one you paste into Contabo. The file without `.pub` never leaves the PC.

**8c. The reinstall. This erases the server. Only press it when items 1, 2 and 4 to 8b are ticked (item 3 was dropped), including the new login key from 8b (its public half ready to paste). No key, no wipe.**
In Contabo's panel: your server → **Reinstall** → **Ubuntu 24.04** → add the public half from 8b as the SSH key (Contabo may call saved keys "secrets") → set a new root password (generate it in Bitwarden, then copy it onto the paper sheet). Confirm. It takes a few minutes.

**8d. Log in both ways, VNC first.** The reinstalled server has a brand-new identity (its host key), so before trusting it over the network, read that identity from the server's own screen.
1. In Contabo's panel, open **VNC** and log in as root with the new root password. Type:
```
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```
   Write down the part that starts `SHA256:` (on paper is fine; it isn't a secret).
2. **PC window:**
```
ssh-keygen -R <SERVER_IP>; ssh -o FingerprintHash=sha256 -i ~/.ssh/anima_server root@<SERVER_IP>
```
*Tip:* the first part forgets the old server's identity. It then says `ED25519 key fingerprint is SHA256:...` and asks "Are you sure you want to continue connecting?". **Type `yes` only if that SHA256 matches what VNC showed, character for character.** If it doesn't match, type `no` and stop: something is between you and the server. Tell Claude.

## 9. Lock the door (10 minutes, right after 8, before anything else)
This block makes the server accept **key logins only**: no passwords over the network. It also turns on a firewall that only lets logins in, and fail2ban, which bans addresses that keep guessing. The reviewer checks it before you paste it (the third pasted exception in AGENTS.md).

**Keep your current login open the whole time.** Test in a second window before closing the first.

**Server window** (paste all of it at once):
```
systemd-run --unit=anima-p0-lock --collect -p StandardOutput=append:/root/p0-lock.log -p StandardError=append:/root/p0-lock.log /bin/bash -c 'set -e; trap "echo FAILED" ERR; export DEBIAN_FRONTEND=noninteractive; apt-get update; apt-get install -y ufw fail2ban; printf "PasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin prohibit-password\n" > /etc/ssh/sshd_config.d/10-anima-keys-only.conf; mkdir -p /run/sshd; sshd -t; systemctl restart ssh; ufw allow OpenSSH; ufw --force enable; systemctl enable --now fail2ban; echo "--- check:"; sshd -T | grep -E "^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin) "; ufw status; echo DONE' || echo "FAILED to start"; sleep 3; tail -n 50 -f /root/p0-lock.log
```
*Tip:* it's one line on purpose. `systemd-run` hands every step to the server to run in the background, so **if your window drops, the job keeps going**. The last part shows the log as it runs. Wait for the last line to say **DONE** or **FAILED**. If it says FAILED, the lines just above show which step broke: copy them and tell Claude. Then press **Ctrl+C** to stop watching; that doesn't stop anything. If the window closed, log back in and run `tail -n 50 /root/p0-lock.log` to read it. `mkdir -p /run/sshd` only makes a folder the login-settings check needs on Ubuntu 24.04; restarting the login service doesn't drop your open session.

*What you should see at the end:* `passwordauthentication no`, `kbdinteractiveauthentication no`, `permitrootlogin without-password` (that's how the server spells "keys only"), and `Status: active` with OpenSSH allowed. The file name starts with 10 so it wins over Ubuntu's own login settings file, which comes later alphabetically.

**Then the proof.** In a **second PC window**, try a password login, which must be refused:
```
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password root@<SERVER_IP>
```
It must say **Permission denied (publickey)**. Then check your key still works in that same second window:
```
ssh -i ~/.ssh/anima_server root@<SERVER_IP> "echo key login works"
```
VNC stays the fallback if anything goes wrong.

---
**When all 9 are ticked, P0 has passed.** Then P3 (getting signed code onto the server) is the next thing that touches it, after P1, P14, P2 and P3 are reviewed and merged.
