# AWS Deployment Assignment — Express Frontend + Flask Backend

Full-stack web application consisting of a **Node.js / Express** frontend (port `3000`) and a **Python / Flask** backend (port `5000`), deployed on AWS (`ap-southeast-2`) across three configurations:

1. **Task 1 — Single EC2 Instance:** Both Flask and Express running on a single Amazon EC2 instance (`BACKEND_URL=http://localhost:5000`).
2. **Task 2 — Separate EC2 Instances:** Flask backend and Express frontend running on two separate EC2 instances connected via VPC/Security Group (`BACKEND_URL=http://<BACKEND_IP>:5000`).
3. **Task 3 — Docker Containers on AWS ECR, ECS & VPC:** Container images pushed to Amazon ECR and deployed on Amazon ECS inside a custom VPC.

## Project Structure

```text
AWS_Satyam/
├── .gitignore
├── README.md
├── docker-compose.yaml
├── backend/
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── app.py
│   └── requirements.txt
└── frontend/
    ├── .dockerignore
    ├── Dockerfile
    ├── index.js
    ├── package.json
    ├── package-lock.json
    └── public/
        └── index.html
```

## Endpoints

### Flask Backend (`:5000`)
- `GET /` — Returns `{"message": "Flask Backend is running!"}`
- `GET /health` — Health check endpoint returning `{"status": "healthy"}`
- `POST /submit` — Accepts `{ name, email }` JSON or form data and returns a confirmation JSON payload

### Express Frontend (`:3000`)
- `GET /` — Serves the HTML submission form (`frontend/public/index.html`)
- `GET /health` — Returns frontend health and configured `BACKEND_URL`
- `POST /submit` — Forwards form data to `${BACKEND_URL}/submit` and renders the JSON response

## Run Locally with Docker Compose

```bash
docker compose up --build
```

Open `http://localhost:3000` in your browser and submit the form.

## Run Locally Without Docker

Terminal 1 (Backend):
```bash
cd backend
pip install -r requirements.txt
python app.py
```

Terminal 2 (Frontend):
```bash
cd frontend
npm install
node index.js
```
