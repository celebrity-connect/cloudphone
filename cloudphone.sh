#!/data/data/com.termux/files/usr/bin/bash

# ╔══════════════════════════════════════════════════════╗
# ║              CLOUD PHONE - TERMUX EDITION            ║
# ║         Full browser with persistent storage         ║
# ╚══════════════════════════════════════════════════════╝

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

CHROMIUM_PROFILE="$HOME/.config/chromium"
BACKUP_DIR="$HOME/cloudphone-backup"
LOG="$HOME/.cloudphone.log"

print_banner() {
  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════════╗"
  echo "  ║          ☁  CLOUD PHONE  ☁              ║"
  echo "  ║     Share your browser via a link        ║"
  echo "  ╚══════════════════════════════════════════╝"
  echo -e "${NC}"
}

step() {
  echo -e "\n${YELLOW}${BOLD}[$1/6] $2${NC}"
}

ok() {
  echo -e "  ${GREEN}✔ $1${NC}"
}

err() {
  echo -e "  ${RED}✘ $1${NC}"
}

info() {
  echo -e "  ${CYAN}→ $1${NC}"
}

# ─────────────────────────────────────────────
# STEP 1: Install all required packages
# ─────────────────────────────────────────────
install_packages() {
  step 1 "Installing required packages..."

  # Add x11 repo if not already added
  if [ ! -f "$PREFIX/etc/apt/sources.list.d/x11.list" ]; then
    info "Adding x11 repository..."
    pkg install x11-repo -y -q 2>>"$LOG"
  fi

  PACKAGES=(
    "tigervnc"
    "openbox"
    "obconf"
    "chromium"
    "novnc"
    "websockify"
    "openssh"
    "xfce4-terminal"
    "xfce4"
    "dbus"
  )

  pkg update -y -q 2>>"$LOG"

  for p in "${PACKAGES[@]}"; do
    if ! pkg list-installed 2>/dev/null | grep -q "^$p"; then
      info "Installing $p..."
      pkg install "$p" -y -q 2>>"$LOG"
    fi
  done

  ok "All packages installed"
}

# ─────────────────────────────────────────────
# STEP 2: Configure Chromium for auto-save
# ─────────────────────────────────────────────
configure_chromium() {
  step 2 "Configuring Chromium (passwords, sessions, history)..."

  mkdir -p "$CHROMIUM_PROFILE/Default"

  # Write Chromium Preferences for auto-save everything
  PREFS_FILE="$CHROMIUM_PROFILE/Default/Preferences"

  if [ ! -f "$PREFS_FILE" ]; then
    cat > "$PREFS_FILE" << 'PREFS'
{
  "browser": {
    "check_default_browser": false,
    "show_home_button": true
  },
  "credentials_enable_service": true,
  "profile": {
    "password_manager_enabled": true,
    "default_content_setting_values": {
      "cookies": 1
    },
    "exit_type": "Normal",
    "exited_cleanly": true
  },
  "session": {
    "restore_on_startup": 1,
    "startup_urls": ["https://www.google.com"]
  },
  "history": {
    "saving_disabled": false
  },
  "privacy": {
    "clear_on_exit": false
  },
  "savefile": {
    "default_directory": "/data/data/com.termux/files/home/Downloads"
  },
  "download": {
    "default_directory": "/data/data/com.termux/files/home/Downloads",
    "prompt_for_download": false
  }
}
PREFS
    ok "Chromium preferences created"
  else
    ok "Chromium preferences already exist — keeping your saved data"
  fi

  # Create Local State for password saving
  LOCAL_STATE="$CHROMIUM_PROFILE/Local State"
  if [ ! -f "$LOCAL_STATE" ]; then
    cat > "$LOCAL_STATE" << 'LS'
{
  "os_crypt": {
    "audit_enabled": true
  },
  "profile": {
    "info_cache": {
      "Default": {
        "name": "Cloud Phone User",
        "avatar_icon": "chrome://theme/IDR_PROFILE_AVATAR_0"
      }
    },
    "last_used": "Default"
  }
}
LS
    ok "Local state configured"
  fi

  mkdir -p "$HOME/Downloads"
  ok "Downloads folder ready at ~/Downloads"
}

# ─────────────────────────────────────────────
# STEP 3: Set up VNC password
# ─────────────────────────────────────────────
setup_vnc() {
  step 3 "Setting up VNC..."

  mkdir -p "$HOME/.vnc"

  if [ ! -f "$HOME/.vnc/passwd" ]; then
    echo -e "  ${CYAN}Create a password (people will need this to connect):${NC}"
    vncpasswd
  else
    ok "VNC password already set"
    echo -e "  ${CYAN}  Want to change the password? Run: vncpasswd${NC}"
  fi

  # xstartup: launches XFCE desktop
  cat > "$HOME/.vnc/xstartup" << 'XSTART'
#!/data/data/com.termux/files/usr/bin/bash
export DISPLAY=:1
export XDG_RUNTIME_DIR=$TMPDIR
dbus-launch --exit-with-session startxfce4 &
XSTART
  chmod +x "$HOME/.vnc/xstartup"

  ok "VNC configured"
}

# ─────────────────────────────────────────────
# STEP 4: Configure desktop autostart
# ─────────────────────────────────────────────
setup_desktop() {
  step 4 "Configuring desktop & browser autostart..."

  # XFCE autostart directory
  mkdir -p "$HOME/.config/autostart"

  # Autostart Chromium when desktop loads
  cat > "$HOME/.config/autostart/chromium.desktop" << 'DESK'
[Desktop Entry]
Type=Application
Name=Chromium Browser
Exec=chromium --no-sandbox --disable-gpu --no-first-run --disable-infobars --start-maximized --password-store=basic --enable-features=PasswordImport --restore-last-session https://www.google.com
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
DESK

  # XFCE panel config (minimal, clean)
  mkdir -p "$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"

  ok "Desktop autostart configured — Chromium opens automatically"
}

# ─────────────────────────────────────────────
# STEP 5: Start VNC + noVNC
# ─────────────────────────────────────────────
start_server() {
  step 5 "Starting VNC server & noVNC..."

  # Kill any old sessions cleanly
  vncserver -kill :1 2>/dev/null
  pkill -f websockify 2>/dev/null
  pkill -f ngrok 2>/dev/null
  pkill -f "ssh.*serveo" 2>/dev/null
  sleep 1

  # Start VNC server
  vncserver :1 \
    -geometry 1280x720 \
    -depth 24 \
    -localhost \
    -fg &
  VNC_PID=$!
  sleep 3

  # Check VNC started
  if pgrep -x "Xvnc" > /dev/null; then
    ok "VNC server running on :1"
  else
    err "VNC failed to start. Check log: $LOG"
    exit 1
  fi

  # Start noVNC websocket bridge
  websockify \
    --web "$PREFIX/share/novnc" \
    --heartbeat 30 \
    6080 localhost:5901 >> "$LOG" 2>&1 &
  NOVNC_PID=$!
  sleep 2

  if pgrep -f "websockify" > /dev/null; then
    ok "noVNC running on port 6080"
  else
    err "noVNC failed to start. Check log: $LOG"
    exit 1
  fi
}

# ─────────────────────────────────────────────
# STEP 6: Create public share link
# ─────────────────────────────────────────────
create_link() {
  step 6 "Creating your shareable link..."
  echo ""

  echo -e "  ${BOLD}Choose tunnel method:${NC}"
  echo -e "  ${CYAN}1)${NC} ngrok  — Fast, reliable (free account needed for fixed link)"
  echo -e "  ${CYAN}2)${NC} serveo — No account needed, might be slower"
  echo ""
  read -p "  Enter 1 or 2 [default: 1]: " CHOICE
  CHOICE=${CHOICE:-1}

  echo ""
  echo -e "${GREEN}${BOLD}"
  echo "  ╔══════════════════════════════════════════════════╗"
  echo "  ║  Your cloud phone link will appear below        ║"
  echo "  ║  Share it — anyone can open it in a browser     ║"
  echo "  ║  Press Ctrl+C to stop sharing                   ║"
  echo "  ╚══════════════════════════════════════════════════╝"
  echo -e "${NC}"

  if [ "$CHOICE" = "2" ]; then
    info "Starting serveo tunnel..."
    ssh -o StrictHostKeyChecking=no \
        -o ServerAliveInterval=30 \
        -R 80:localhost:6080 serveo.net
  else
    if ! command -v ngrok &>/dev/null; then
      info "ngrok not found — installing..."
      pkg install ngrok -y -q 2>>"$LOG"
    fi
    info "Starting ngrok tunnel..."
    info "Tip: Add your ngrok authtoken for a fixed link:"
    info "     ngrok config add-authtoken YOUR_TOKEN"
    echo ""
    ngrok http 6080
  fi
}

# ─────────────────────────────────────────────
# AUTO BACKUP (runs silently before start)
# ─────────────────────────────────────────────
auto_backup() {
  if [ -d "$CHROMIUM_PROFILE" ]; then
    mkdir -p "$BACKUP_DIR"
    cp -r "$CHROMIUM_PROFILE" "$BACKUP_DIR/chromium-$(date +%F)" 2>/dev/null
    # Keep only last 3 backups
    ls -dt "$BACKUP_DIR"/chromium-* 2>/dev/null | tail -n +4 | xargs rm -rf 2>/dev/null
  fi
}

# ─────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────
main() {
  clear
  print_banner

  echo -e "  ${CYAN}Logs saved to: $LOG${NC}\n"
  > "$LOG"  # Clear old log

  install_packages
  configure_chromium
  setup_vnc
  setup_desktop
  auto_backup
  start_server
  create_link
}

main
