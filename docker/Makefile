COMPOSE := podman compose

.PHONY: up down restart ps logs pull

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f

pull:
	$(COMPOSE) pull
