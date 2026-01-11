#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🐮 PyBeef Status Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check PyBeef
if pgrep -f "python3 server.py" > /dev/null; then
    PID=$(pgrep -f "python3 server.py")
    echo -e "${GREEN}✓ PyBeef: Running${NC} (PID: $PID)"
else
    echo -e "${RED}✗ PyBeef: Not running${NC}"
fi

# Check Cloudflare
if pgrep -f "cloudflared" > /dev/null; then
    PID=$(pgrep -f "cloudflared")
    echo -e "${GREEN}✓ Cloudflare Tunnel: Active${NC} (PID: $PID)"
else
    echo -e "${RED}✗ Cloudflare Tunnel: Not active${NC}"
fi

echo ""

# Show current URL if available
if [ -f ~/pybeef/current_url.txt ]; then
    URL=$(cat ~/pybeef/current_url.txt)
    echo -e "${YELLOW}Current URL:${NC}"
    echo "$URL/admin"
else
    echo -e "${YELLOW}No active session${NC}"
fi

echo ""