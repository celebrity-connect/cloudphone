#!/data/data/com.termux/files/usr/bin/bash

# ══════════════════════════════════════════
#   CLOUD PHONE — Stop All Services
# ══════════════════════════════════════════

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "\n${YELLOW}  Stopping Cloud Phone...${NC}\n"

vncserver -kill :1 2>/dev/null  && echo -e "  ${GREEN}✔ VNC stopped${NC}"
pkill -f websockify 2>/dev/null && echo -e "  ${GREEN}✔ noVNC stopped${NC}"
pkill -f ngrok 2>/dev/null      && echo -e "  ${GREEN}✔ ngrok stopped${NC}"
pkill -f "ssh.*serveo" 2>/dev/null && echo -e "  ${GREEN}✔ serveo stopped${NC}"
pkill -f chromium 2>/dev/null   && echo -e "  ${GREEN}✔ Chromium stopped${NC}"

echo -e "\n  ${GREEN}All services stopped. Your browser data is saved.${NC}\n"
