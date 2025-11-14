# ===== Config =====
COMPOSE ?= docker compose
PROFILE ?=           # e.g. PROFILE=full
PROJECT ?= sbc       # docker compose project name (optional)

# Common compose flags
CF = $(if $(PROFILE),--profile $(PROFILE),) $(if $(PROJECT),-p $(PROJECT),)

# Internal helper: check .env exists
define check_env
	@if [ ! -f .env ]; then \
		echo "❌ .env not found in $$(pwd)"; \
		exit 1; \
	fi
endef

# Internal helper: wait for a service to be healthy
# Usage: make wait S=traefik   or   make wait S=vectordb
S ?=
define wait_healthy
	@if [ -z "$(S)" ]; then \
		echo "Usage: make wait S=<service>"; exit 2; \
	fi; \
	echo "⏳ Waiting for $(S) to be healthy..."; \
	for i in $$(seq 1 60); do \
		status=$$($(COMPOSE) $(CF) ps --services --filter "status=running" | grep -E "^$(S)$$" || true); \
		if [ -n "$$status" ]; then \
			health=$$(docker inspect --format='{{json .State.Health.Status}}' $$(docker ps --filter name=$(PROJECT)_$(S)_ --format '{{.ID}}') 2>/dev/null || echo "null"); \
			if echo "$$health" | grep -q '"healthy"'; then \
				echo "✅ $(S) is healthy"; exit 0; \
			fi; \
		fi; \
		sleep 2; \
	done; \
	echo "⚠️  Timed out waiting for $(S) to be healthy"; exit 1
endef

.PHONY: help
help:
	@echo "Make targets:"
	@echo "  make up              - Bootstrap folders, then start all services"
	@echo "  make upf             - Same as up, but rebuild changed images"
	@echo "  make down            - Stop and remove containers"
	@echo "  make restart         - Restart all containers"
	@echo "  make ps              - Show status"
	@echo "  make logs            - Tail logs (CTRL+C to exit)"
	@echo "  make logs S=svc      - Tail logs for a single service"
	@echo "  make pull            - Pull images"
	@echo "  make prune           - Remove stopped containers, networks, dangling images"
	@echo "  make init-folders    - Run bootstrap-paths.sh"
	@echo "  make wait S=svc      - Wait until a service is healthy"
	@echo ""
	@echo "Environment:"
	@echo "  PROFILE=<name> to use a compose profile (e.g., full)"
	@echo "  PROJECT=<name> to set compose project (default: sbc)"

.PHONY: init-folders
init-folders:
	$(call check_env)
	@chmod +x ./bootstrap-paths.sh
	@./bootstrap-paths.sh

.PHONY: up
up: init-folders
	$(call check_env)
	$(COMPOSE) $(CF) up -d

.PHONY: upf
upf: init-folders
	$(call check_env)
	$(COMPOSE) $(CF) up -d --build

.PHONY: down
down:
	$(COMPOSE) $(CF) down

.PHONY: restart
restart:
	$(COMPOSE) $(CF) restart

.PHONY: ps
ps:
	$(COMPOSE) $(CF) ps

.PHONY: logs
logs:
	@if [ -n "$(S)" ]; then \
		$(COMPOSE) $(CF) logs -f $(S); \
	else \
		$(COMPOSE) $(CF) logs -f; \
	fi

.PHONY: pull
pull:
	$(COMPOSE) $(CF) pull

.PHONY: prune
prune:
	docker system prune -f

.PHONY: wait
wait:
	$(call wait_healthy)
