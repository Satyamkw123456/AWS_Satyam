#!/usr/bin/env bash
set -euo pipefail

BACKEND_URL="${1:?Usage: deploy_frontend_ec2.sh <BACKEND_URL> [REPO_URL]}"
REPO_URL="${2:-https://github.com/Satyamkw123456/AWS_Satyam.git}"
APP_DIR="/home/ubuntu/AWS_Satyam"

echo "=== [1/3] Installing Node.js 22 & Git ==="
sudo apt-get update -y
sudo apt-get install -y git curl ca-certificates
if ! command -v node >/dev/null 2>&1 || [ "$(node -v | sed 's/v//' | cut -d. -f1)" -lt 20 ]; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt-get install -y nodejs
fi

echo "=== [2/3] Cloning/updating repository ==="
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$APP_DIR"
fi

echo "=== [3/3] Setting up Express frontend (BACKEND_URL=$BACKEND_URL) ==="
cd "$APP_DIR/frontend"
npm install --omit=dev

sudo tee /etc/systemd/system/express-frontend.service >/dev/null <<EOF
[Unit]
Description=Express Frontend Service
After=network.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu/AWS_Satyam/frontend
Environment=PORT=3000
Environment=BACKEND_URL=${BACKEND_URL}
ExecStart=/usr/bin/node /home/ubuntu/AWS_Satyam/frontend/index.js
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now express-frontend
sudo systemctl restart express-frontend

echo "=== Express Frontend deployment complete ==="
sudo systemctl --no-pager status express-frontend | head -n 20
