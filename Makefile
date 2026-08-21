.PHONY: build up down migrate logs shell health

build:
	docker compose build

up:
	docker compose up -d

down:
	docker compose down

migrate:
	docker compose run --rm backend python manage.py migrate

logs:
	docker compose logs -f

shell:
	docker compose run --rm backend python manage.py shell

health:
	curl -f http://localhost:8000/health && echo " -> healthy"

createadmin:
	docker compose run --rm backend python manage.py createsuperuser
