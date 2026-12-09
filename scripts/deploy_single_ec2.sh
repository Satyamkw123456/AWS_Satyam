#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${1:-https://github.com/Satyamkw123456/AWS_Satyam.git}"
APP_DIR="/home/ubuntu/AWS_Satyam"

echo "=== [1/4] Installing system packages ==="
sudo apt-get update -y
sudo apt-get install -y git python3 python3-pip python3-venv curl ca-certificates
if ! command -v node >/dev/null 2>&1 || [ "$(node -v | sed 's/v//' | cut -d. -f1)" -lt 20 ]; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt-get install -y nodejs
fi

echo "=== [2/4] Cloning/updating repository ==="
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$APP_DIR"
fi

echo "=== [3/4] Setting up Flask backend ==="
cd "$APP_DIR/backend"
python3 -m venv .venv
.venv/bin/pip install --upgrade pip
.venv/bin/pip install -r requirements.txt

echo "=== [4/4] Setting up Express frontend ==="
cd "$APP_DIR/frontend"
npm install --omit=dev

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

sudo tee /etc/systemd/system/express-frontend.service >/dev/null <<'EOF'
[Unit]
Description=Express Frontend Service
After=network.target flask-backend.service

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu/AWS_Satyam/frontend
Environment=PORT=3000
Environment=BACKEND_URL=http://localhost:5000
ExecStart=/usr/bin/node /home/ubuntu/AWS_Satyam/frontend/index.js
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now flask-backend express-frontend
sudo systemctl restart flask-backend express-frontend

echo "=== Deployment complete ==="
sudo systemctl --no-pager status flask-backend express-frontend | head -n 40
