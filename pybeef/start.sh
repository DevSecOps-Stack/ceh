#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

clear

echo -e "${GREEN}"
echo "╔════════════════════════════════════════════╗"
echo "║    🐮 PyBeef + Cloudflare Launcher        ║"
echo "║       Professional Setup v1.0             ║"
echo "╚════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if PyBeef is already running
if pgrep -f "python3 server.py" > /dev/null; then
    echo -e "${YELLOW}⚠️  PyBeef is already running!${NC}"
    echo ""
    read -p "Kill existing process and restart? (y/n): " restart
    if [ "$restart" = "y" ]; then
        pkill -f "python3 server.py"
        pkill -f "cloudflared"
        echo -e "${GREEN}✓ Stopped existing processes${NC}"
        sleep 2
    else
        exit 0
    fi
fi

# Start PyBeef in background
echo -e "${CYAN}[*] Starting PyBeef server...${NC}"
cd ~/pybeef
python3 server.py > pybeef.log 2>&1 &
BEEF_PID=$!

# Wait for PyBeef to start
sleep 3

# Check if PyBeef started successfully
if ! ps -p $BEEF_PID > /dev/null; then
    echo -e "${RED}✗ PyBeef failed to start!${NC}"
    echo -e "${RED}Check pybeef.log for errors${NC}"
    exit 1
fi

echo -e "${GREEN}✓ PyBeef started (PID: $BEEF_PID)${NC}"

# Start Cloudflare tunnel
echo -e "${CYAN}[*] Starting Cloudflare tunnel...${NC}"
cloudflared tunnel --url http://localhost:9000 > tunnel.log 2>&1 &
TUNNEL_PID=$!

# Wait for tunnel to establish
echo -e "${CYAN}[*] Waiting for tunnel URL...${NC}"
sleep 5

# Extract URL from log
URL=$(grep -oP 'https://[a-z0-9-]+\.trycloudflare\.com' tunnel.log | head -1)

if [ -z "$URL" ]; then
    echo -e "${RED}✗ Failed to get tunnel URL${NC}"
    echo -e "${RED}Check tunnel.log for errors${NC}"
    kill $BEEF_PID $TUNNEL_PID
    exit 1
fi

# Display information
clear
echo -e "${GREEN}"
echo "╔════════════════════════════════════════════╗"
echo "║    🐮 PyBeef is LIVE!                     ║"
echo "╚════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""
echo -e "${GREEN}✅ PyBeef Server: ${NC}Running (PID: $BEEF_PID)"
echo -e "${GREEN}✅ Cloudflare Tunnel: ${NC}Active (PID: $TUNNEL_PID)"
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📡 Your Public URLs:${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${GREEN}Admin Panel:${NC}"
echo -e "  ${URL}/admin"
echo ""
echo -e "${GREEN}Demo Page (for testing):${NC}"
echo -e "  ${URL}/demo"
echo ""
echo -e "${GREEN}Hook Script:${NC}"
echo -e "  ${URL}/hook.js"
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 Phishing Pages:${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# List HTML files if they exist
if ls ~/pybeef/*.html 1> /dev/null 2>&1; then
    for file in ~/pybeef/*.html; do
        filename=$(basename "$file")
        echo -e "${GREEN}${filename}:${NC}"
        echo -e "  ${URL}/${filename}"
        echo ""
    done
else
    echo -e "${YELLOW}No phishing pages found yet${NC}"
    echo -e "Create them in: ~/pybeef/yourpage.html"
    echo ""
fi

echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}💡 Quick Tips:${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "• Open admin panel first: ${GREEN}${URL}/admin${NC}"
echo -e "• Test with demo page: ${GREEN}${URL}/demo${NC}"
echo -e "• Share phishing pages with targets"
echo -e "• Watch victims appear in admin panel"
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${RED}⚠️  Press Ctrl+C to stop everything${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Save URL to file for later reference
echo "$URL" > ~/pybeef/current_url.txt

# Trap Ctrl+C to cleanup
trap "echo ''; echo -e '${YELLOW}[*] Shutting down...${NC}'; kill $BEEF_PID $TUNNEL_PID 2>/dev/null; echo -e '${GREEN}✓ Stopped PyBeef and tunnel${NC}'; exit 0" INT

# Keep script running and show live logs
echo -e "${YELLOW}📊 Live Activity (Ctrl+C to stop):${NC}"
echo ""
tail -f pybeef.log