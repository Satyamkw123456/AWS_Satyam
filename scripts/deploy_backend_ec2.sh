#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${1:-https://github.com/Satyamkw123456/AWS_Satyam.git}"
APP_DIR="/home/ubuntu/AWS_Satyam"

echo "=== [1/3] Installing Python & Git ==="
sudo apt-get update -y
sudo apt-get install -y git python3 python3-pip python3-venv curl

echo "=== [2/3] Cloning/updating repository ==="
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$APP_DIR"
fi

echo "=== [3/3] Setting up Flask backend ==="
cd "$APP_DIR/backend"
python3 -m venv .venv
.venv/bin/pip install --upgrade pip
.venv/bin/pip install -r requirements.txt

sudo tee /etc/systemd/system/flask-backend.service >/dev/null <<'EOF'
[Unit]
Description=Flask Backend Service
After=network.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu/AWS_Satyam/backend
Environment=PORT=5000
ExecStart=/home/ubuntu/AWS_Satyam/backend/.venv/bin/python /home/ubuntu/AWS_Satyam/backend/app.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now flask-backend
sudo systemctl restart flask-backend

echo "=== Flask Backend deployment complete ==="
sudo systemctl --no-pager status flask-backend | head -n 20
