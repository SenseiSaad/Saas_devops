# Cloud Task Platform

A small but real SaaS-style task management application built to be deployed on
AWS (ALB → ECS → Django). It demonstrates a working deployment target with
authentication, CRUD task management, and a `/health` endpoint used for
load-balancer health checks.

## Architecture

```
ALB
 ↓
ECS (Fargate)
 ↓
Django (DRF)
 ↓
PostgreSQL
```

```
cloud-task-platform/
├── frontend/      Next.js (TypeScript, App Router)
├── backend/       Django REST Framework (JWT auth)
├── docker/        Dockerfiles for backend & frontend
├── docker-compose.yml
├── .env.example
├── .gitignore
├── Makefile
└── README.md
```

## Tech Stack

- **Frontend**: Next.js 14 + React 18 + TypeScript
- **Backend**: Django 4.2 + Django REST Framework + SimpleJWT
- **Database**: PostgreSQL
- **Auth**: JWT (access + refresh tokens)
- **Containerization**: Docker / docker-compose

## API Endpoints

| Method | Path                  | Auth | Description              |
|--------|-----------------------|------|--------------------------|
| POST   | `/api/auth/register`  | No   | Register a new user      |
| POST   | `/api/auth/login`     | No   | Obtain JWT tokens        |
| POST   | `/api/auth/refresh`   | No   | Refresh access token     |
| GET    | `/api/tasks`          | Yes  | List user's tasks        |
| POST   | `/api/tasks`          | Yes  | Create a task            |
| PUT    | `/api/tasks/:id`      | Yes  | Update a task            |
| DELETE | `/api/tasks/:id`      | Yes  | Delete a task            |
| GET    | `/health`             | No   | Health check (`healthy`) |

The `/health` endpoint returns `{"status": "healthy"}` with HTTP 200 — this is
what the ALB target group uses to decide whether an ECS task is healthy.

## Running Locally with Docker

```bash
cp .env.example .env
docker compose up --build
```

- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- Health: http://localhost:8000/health

## Running Locally without Docker (dev)

Backend:

```bash
cd backend
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

Frontend:

```bash
cd frontend
npm install
npm run dev
```

## Makefile Helpers

```bash
make build     # build docker images
make up        # start all services
make down      # stop all services
make migrate   # run Django migrations
make logs      # tail logs
```

## Deployment Notes (AWS)

- The backend container is the "real deployment target" that runs behind the ALB.
- Configure the ECS task definition to pass the same env vars from `.env.example`
  (minus `NEXT_PUBLIC_API_URL`, which is baked into the frontend build).
- Point the ALB target group's health check at `GET /health`.
- Use a secrets manager (e.g. AWS Secrets Manager / SSM) for `SECRET_KEY` and
  `POSTGRES_PASSWORD` rather than plaintext env files in production.
# Saas_devops
