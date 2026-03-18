#!/data/data/com.termux/files/usr/bin/bash

# ══════════════════════════════════════════
#   CLOUD PHONE — Restore Browser Backup
# ══════════════════════════════════════════

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

BACKUP_DIR="$HOME/cloudphone-backup"
CHROMIUM_PROFILE="$HOME/.config/chromium"

echo -e "${CYAN}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║     CLOUD PHONE — Restore Backup     ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

# List available backups
if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A $BACKUP_DIR 2>/dev/null)" ]; then
  echo -e "${RED}  No backups found in $BACKUP_DIR${NC}"
  exit 1
fi

echo -e "${YELLOW}  Available backups:${NC}\n"
BACKUPS=($(ls -dt "$BACKUP_DIR"/chromium-* 2>/dev/null))

for i in "${!BACKUPS[@]}"; do
  BNAME=$(basename "${BACKUPS[$i]}")
  BSIZE=$(du -sh "${BACKUPS[$i]}" 2>/dev/null | cut -f1)
  echo -e "  ${CYAN}$((i+1)))${NC} $BNAME  (${BSIZE})"
done

echo ""
read -p "  Choose backup to restore [1-${#BACKUPS[@]}]: " CHOICE

if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ] && [ "$CHOICE" -le "${#BACKUPS[@]}" ]; then
  SELECTED="${BACKUPS[$((CHOICE-1))]}"
  echo ""
  echo -e "${YELLOW}  Restoring from: $(basename $SELECTED)${NC}"

  # Kill Chromium if running
  pkill -f chromium 2>/dev/null
  sleep 1

  # Backup current before overwriting
  if [ -d "$CHROMIUM_PROFILE" ]; then
    mv "$CHROMIUM_PROFILE" "${CHROMIUM_PROFILE}.old.$(date +%s)"
    echo -e "  ${CYAN}→ Current profile saved as backup${NC}"
  fi

  cp -r "$SELECTED" "$CHROMIUM_PROFILE"
  echo -e "\n  ${GREEN}✔ Restored successfully!${NC}"
  echo -e "  ${CYAN}→ Restart cloudphone.sh to use it${NC}"
else
  echo -e "${RED}  Invalid choice${NC}"
  exit 1
fi
