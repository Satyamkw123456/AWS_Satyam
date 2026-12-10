# AWS Deployment Assignment — Express Frontend + Flask Backend

Full-stack web application consisting of a **Node.js / Express** frontend (port `3000`) and a **Python / Flask** backend (port `5000`), deployed on **AWS (`ap-southeast-2`, Sydney)** across three configurations:

1. **Task 1 — Single Amazon EC2 Instance:** Both Flask (`:5000`) and Express (`:3000`) running on a single `t3.micro` Ubuntu 24.04 EC2 instance (`BACKEND_URL=http://localhost:5000`).
2. **Task 2 — Separate Amazon EC2 Instances:** Flask backend (`task2-flask-backend`) and Express frontend (`task2-express-frontend`) running on two separate `t3.micro` EC2 instances in `ap-southeast-2a`, communicating over VPC Private IPv4 (`BACKEND_URL=http://172.31.4.146:5000`) with Security Group-to-Security Group rules (`task2-frontend-sg` → `task2-backend-sg`).
3. **Task 3 — Docker Containers on AWS ECR, ECS & VPC:** Docker images pushed to Amazon ECR (`aws-satyam-backend` & `aws-satyam-frontend`) and deployed as an ECS Fargate task (`aws-satyam-task:1`) inside a custom VPC (`project-vpc`, `10.0.0.0/16`) with 2 public subnets and an Internet Gateway.

## Deployed URLs & Links

| Resource | Link / Endpoint | Notes |
| :--- | :--- | :--- |
| **GitHub Repository** | https://github.com/Satyamkw123456/AWS_Satyam | Full source code, Dockerfiles, ECS task definition, scripts & documentation |
| **Task 1 (Single EC2) Frontend** | `http://3.25.89.87:3000` | Verified live (`http://3.25.89.87:5000/` for backend); terminated after screenshots to avoid charges |
| **Task 2 (Separate EC2) Frontend** | `http://16.176.181.219:3000` | Verified live (private backend `172.31.4.146:5000`); terminated after screenshots to avoid charges |
| **Task 3 (ECR + ECS + VPC) Frontend** | `http://16.179.203.237:3000` | Verified live (`http://16.179.203.237:5000/` for backend); ECS service scaled to `0` desired tasks when idle |
| **ECR Backend URI** | `213102790305.dkr.ecr.ap-southeast-2.amazonaws.com/aws-satyam-backend:latest` | Linux/AMD64 image (`51.39 MB`) |
| **ECR Frontend URI** | `213102790305.dkr.ecr.ap-southeast-2.amazonaws.com/aws-satyam-frontend:latest` | Linux/AMD64 image (`65.05 MB`) |

> **Cost-Control Note:** Per assignment instructions, EC2 instances were stopped/terminated after verification and the ECS service (`aws-satyam-service`) is kept at `desiredCount = 0` when not in use to avoid ongoing AWS charges.

## Project Structure

```text
AWS_Satyam/
├── .gitattributes
├── .gitignore
├── Documentation.docx
├── README.md
├── docker-compose.yaml
├── backend/
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── app.py
│   └── requirements.txt
├── ecs/
│   └── aws-satyam-task.json
├── frontend/
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── index.js
│   ├── package.json
│   ├── package-lock.json
│   └── public/
│       └── index.html
└── scripts/
    ├── deploy_backend_ec2.sh
    ├── deploy_frontend_ec2.sh
    └── deploy_single_ec2.sh
```

## Endpoints

### Flask Backend (`:5000`)
- `GET /` — Returns `{"message": "Flask Backend is running!"}`
- `GET /health` — Health check endpoint returning `{"status": "healthy"}`
- `POST /submit` — Accepts `{ name, email }` JSON or form data and returns a confirmation JSON payload

### Express Frontend (`:3000`)
- `GET /` — Serves the HTML submission form (`frontend/public/index.html`)
- `GET /health` — Returns frontend health and configured `BACKEND_URL`
- `POST /submit` — Forwards form data to `${BACKEND_URL}/submit` (with `{ proxy: false }`) and renders the JSON response

## Run Locally with Docker Compose

```bash
docker compose up --build
```

Open `http://localhost:3000` in your browser and submit the form.

## Run Locally Without Docker

Terminal 1 (Backend):
```bash
cd backend
python -m venv .venv
# Activate venv, then:
pip install -r requirements.txt
python app.py
```

Terminal 2 (Frontend):
```bash
cd frontend
npm install --omit=dev
node index.js
```
