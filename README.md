# AWS Deployment — Flask Backend & Express Frontend

Deploy a Flask backend and an Express frontend on AWS across three configurations:
1. Single Amazon EC2 instance
2. Separate EC2 instances
3. Docker containers using AWS ECR, ECS, and VPC services

## Links & Deployed URLs

- **GitHub Repository:** https://github.com/Satyamkw123456/AWS_Satyam
- **Task 1 (Single EC2) URL:** `http://3.25.89.87:3000` (Flask backend: `http://3.25.89.87:5000`)
- **Task 2 (Separate EC2) URL:** `http://16.176.181.219:3000` (Flask backend private IP: `172.31.4.146:5000`)
- **Task 3 (ECR + ECS + VPC) URL:** `http://16.179.203.237:3000` (Flask backend: `http://16.179.203.237:5000`)

> **Note (Avoid Cost):** EC2 instances were stopped/terminated after testing and the ECS service is scaled to `0` desired tasks when not in use.

## Project Structure

```text
AWS_Satyam/
├── .gitignore
├── Documentation.docx
├── README.md
├── docker-compose.yaml
├── backend/
│   ├── Dockerfile
│   ├── app.py
│   └── requirements.txt
├── ecs/
│   └── aws-satyam-task.json
└── frontend/
    ├── Dockerfile
    ├── index.js
    ├── package-lock.json
    ├── package.json
    └── public/
        └── index.html
```

## Deployment Tasks

### 1. Single Amazon EC2 Instance
- Ubuntu 24.04 LTS (`t3.micro` in `ap-southeast-2`) with ports `22`, `3000`, and `5000` open.
- Flask runs on port `5000` and Express runs on port `3000`, using `BACKEND_URL=http://localhost:5000`.

### 2. Separate EC2 Instances
- `task2-flask-backend` runs Flask on port `5000`; `task2-express-frontend` runs Express on port `3000`.
- `task2-backend-sg` allows port `5000` from `task2-frontend-sg`, and Express connects using `BACKEND_URL=http://172.31.4.146:5000`.

### 3. Docker Containers with AWS ECR, ECS, and VPC
- Custom VPC (`10.0.0.0/16`) with 2 public subnets and an Internet Gateway (no NAT Gateway).
- Docker images pushed to Amazon ECR (`aws-satyam-backend:latest` and `aws-satyam-frontend:latest`).
- Deployed on ECS Fargate using task definition `ecs/aws-satyam-task.json` and `ecsTaskExecutionRole`.

## Run Locally

Using Docker Compose:
```bash
docker compose up --build
```

Without Docker:
```bash
# Terminal 1 (Backend)
cd backend
pip install -r requirements.txt
python app.py

# Terminal 2 (Frontend)
cd frontend
npm install
node index.js
```

Open `http://localhost:3000` in your browser.
