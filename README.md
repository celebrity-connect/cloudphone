# ☁ Cloud Phone — Termux Edition

Run a full browser in the cloud from your Android phone using Termux. Share it with anyone via a single link. Everything is saved — history, passwords, sessions, cookies — even when the link changes.

---

## What This Does

- Starts a full desktop with **Chromium browser** on your phone
- Makes it accessible from **any browser in the world** via a shareable link
- **Saves everything** — logins, history, passwords, cookies persist forever
- Auto-backs up your browser profile every time you start
- Works with **ngrok** or **serveo** (no account needed for serveo)

---

## Requirements

- Android phone with **Termux** installed
- Termux must be installed from **F-Droid** (NOT the Play Store version — it's outdated)
  - Download F-Droid: https://f-droid.org
  - Then install Termux from F-Droid

---

## Quick Install (Do This Once)

Open Termux and run these commands one by one:

### 1. Give Termux storage permission
```bash
termux-setup-storage
```

### 2. Update Termux packages
```bash
pkg update && pkg upgrade -y
```

### 3. Install git
```bash
pkg install git -y
```

### 4. Clone this repository
```bash
git clone https://github.com/YOUR_USERNAME/cloudphone.git
cd cloudphone
```

### 5. Make all scripts executable
```bash
chmod +x *.sh
```

### 6. Run the cloud phone
```bash
bash cloudphone.sh
```

That's it. The script handles everything else automatically.

---

## First Run Walkthrough

When you run `cloudphone.sh` for the first time it will:

1. **Install all packages** — tigervnc, openbox, xfce4, chromium, novnc, websockify
2. **Ask you to set a VNC password** — this is what people enter when they open your link
3. **Configure Chromium** — sets up auto-save for passwords, sessions, and history
4. **Set up the desktop** — Chromium opens automatically when someone connects
5. **Start the servers** — VNC + noVNC bridge
6. **Ask which tunnel to use** — ngrok or serveo — then show you the link

---

## How to Share the Link

After running the script you will see a URL like:

```
https://abc123.ngrok-free.app
```

or with serveo:

```
https://abc123.serveo.net
```

**Send that link to anyone.** They open it in their browser, enter the VNC password you set, and they are inside your cloud phone — full desktop, full browser, can do anything.

---

## Browsing History & Sessions — How It Works

Your browser data is stored on **your phone** at:

```
~/.config/chromium/Default/
```

This folder contains:
| File/Folder | What it stores |
|---|---|
| `History` | All visited URLs and search history |
| `Cookies` | Login sessions (keeps you logged in) |
| `Login Data` | Saved passwords |
| `Bookmarks` | Saved bookmarks |
| `Preferences` | All browser settings |
| `Sessions/` | Open tabs and windows |

**The link is just a tunnel.** When the link changes, the data stays. Every time someone connects — new link or old — they see the same browser with all the same history and logins.

---

## Auto-Save Passwords

Chromium is configured to automatically offer to save passwords. To make sure it is enabled:

1. Open the browser (connect via your link)
2. Go to `chrome://settings/passwords`
3. Make sure **"Offer to save passwords"** is ON
4. Make sure **"Auto Sign-in"** is ON

Every password saved will persist forever in `~/.config/chromium/Default/Login Data`.

---

## Keep Sessions Alive (Stay Logged In)

To stay logged into sites like Instagram, Twitter, Gmail:

1. Open `chrome://settings`
2. Go to **Privacy and security → Cookies and other site data**
3. Make sure **"Clear cookies and site data when you close all windows"** is **OFF**

Cookies are saved in `~/.config/chromium/Default/Cookies` and never cleared unless you do it manually.

---

## Automatic Backups

Every time you start `cloudphone.sh` it automatically backs up your browser profile to:

```
~/cloudphone-backup/chromium-YYYY-MM-DD/
```

The last 3 backups are kept. To restore a backup:

```bash
bash restore.sh
```

---

## Other Scripts

| Script | What it does |
|---|---|
| `cloudphone.sh` | Start everything — main script |
| `stop.sh` | Stop all services cleanly |
| `restore.sh` | Restore a browser backup |

---

## Get a Fixed Permanent Link (ngrok)

By default ngrok gives a new random link every time. To get the same link every time:

1. Create a free account at https://ngrok.com
2. Copy your authtoken from the dashboard
3. Run:
```bash
ngrok config add-authtoken YOUR_TOKEN_HERE
```

Now your link stays the same every time you start.

---

## Keep It Running (Don't Let Phone Sleep)

Install **Termux:Boot** from F-Droid to auto-start on reboot.

To prevent sleep while running:

```bash
termux-wake-lock
```

Run this before starting `cloudphone.sh` to keep the session alive even with the screen off.

---

## Troubleshooting

**VNC won't start**
```bash
vncserver -kill :1
rm -rf /tmp/.X1-lock /tmp/.X11-unix/X1
bash cloudphone.sh
```

**noVNC page won't load**
```bash
pkill -f websockify
websockify --web $PREFIX/share/novnc 6080 localhost:5901 &
```

**Forgot VNC password**
```bash
vncpasswd
```

**Check logs**
```bash
cat ~/.cloudphone.log
```

**Reset browser (keep history)**
```bash
# Only resets settings, keeps your data
rm ~/.config/chromium/Default/Preferences
bash cloudphone.sh
```

**Full browser reset (wipes everything)**
```bash
rm -rf ~/.config/chromium
bash cloudphone.sh
```

---

## File Structure

```
cloudphone/
├── cloudphone.sh     ← Main script (run this)
├── stop.sh           ← Stop all services
├── restore.sh        ← Restore a browser backup
└── README.md         ← This file
```

---

## How to Update

```bash
cd cloudphone
git pull
bash cloudphone.sh
```

---

## Tips

- The desktop resolution is **1280x720** — works well on most screens
- Multiple people can connect to the same link at the same time and share the screen
- Downloaded files go to `~/Downloads` on your phone
- To change the resolution, edit `cloudphone.sh` and change `-geometry 1280x720`
