# Cambiami · atajos de desarrollo.
# Un único Makefile en la raíz. Ningún objetivo contiene claves: las lee del
# entorno o de `.env`.

SHELL := /bin/bash

MOBILE := apps/mobile
SUPABASE ?= supabase

SUPABASE_URL ?= http://127.0.0.1:54321
FUNCTION_URL = $(SUPABASE_URL)/functions/v1/collect-rates

MIN_FLUTTER := 3.50.0
MIN_DART := 3.14.0
MIN_SUPABASE := 3.5.0

BOLD := $(shell tput bold 2>/dev/null)
RESET := $(shell tput sgr0 2>/dev/null)
CYAN := $(shell tput setaf 6 2>/dev/null)

# Patrones de secreto que vigila `git-verify` y `git-history`.
SECRET_PATTERN := sb_secret_[A-Za-z0-9_-]{20,}|SERVICE_ROLE_KEY[[:space:]]*=[[:space:]]*[A-Za-z0-9._-]{32,}|COLLECTOR_SECRET[[:space:]]*=[[:space:]]*[A-Za-z0-9_-]{16,}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}

.PHONY: help doctor \
	install deps setup gen l10n watch fix \
	format format-check analyze test coverage check check-ci \
	run run-linux build-apk apk-install clean \
	db-start db-stop db-status db-lint db-reset test-db db-check \
	hooks commitlint git-verify git-history \
	fn-serve collect deploy drop-feature

##@ Ayuda

help: ## Muestra esta ayuda
	@awk 'BEGIN {FS = ":.*##"; printf "\nUso: make <target>\n"} \
		/^##@/ {printf "\n$(BOLD)%s$(RESET)\n", substr($$0, 5)} \
		/^[a-zA-Z0-9_-]+:.*?##/ {printf "  $(CYAN)%-16s$(RESET) %s\n", $$1, $$2}' \
		$(MAKEFILE_LIST)

doctor: ## Verifica Flutter, Dart, Supabase, Docker, genhtml y los hooks
	@echo "$(BOLD)Toolchain$(RESET)"
	@command -v flutter >/dev/null 2>&1 || { echo "  ✗ flutter no está en el PATH"; exit 1; }
	@have=$$(flutter --version | head -1 | awk '{print $$2}'); \
		printf '%s\n%s\n' "$(MIN_FLUTTER)" "$$have" | sort -V -C \
		&& echo "  ✓ Flutter $$have (mínimo $(MIN_FLUTTER))" \
		|| { echo "  ✗ Flutter $$have < $(MIN_FLUTTER)"; exit 1; }
	@command -v dart >/dev/null 2>&1 || { echo "  ✗ dart no está en el PATH"; exit 1; }
	@have=$$(dart --version 2>&1 | awk '{print $$4}'); \
		printf '%s\n%s\n' "$(MIN_DART)" "$$have" | sort -V -C \
		&& echo "  ✓ Dart $$have (mínimo $(MIN_DART))" \
		|| { echo "  ✗ Dart $$have < $(MIN_DART)"; exit 1; }
	@command -v supabase >/dev/null 2>&1 || { echo "  ✗ supabase no está en el PATH"; exit 1; }
	@have=$$(supabase --version); \
		printf '%s\n%s\n' "$(MIN_SUPABASE)" "$$have" | sort -V -C \
		&& echo "  ✓ Supabase $$have (mínimo $(MIN_SUPABASE))" \
		|| { echo "  ✗ Supabase $$have < $(MIN_SUPABASE)"; exit 1; }
	@command -v docker >/dev/null 2>&1 || { echo "  ✗ docker no está en el PATH"; exit 1; }
	@docker info >/dev/null 2>&1 \
		&& echo "  ✓ Docker responde" \
		|| { echo "  ✗ Docker no responde (¿está arrancado?)"; exit 1; }
	@command -v genhtml >/dev/null 2>&1 || { echo "  ✗ genhtml no está en el PATH"; exit 1; }
	@echo "  ✓ genhtml"
	@if command -v gitleaks >/dev/null 2>&1; then \
		echo "  ✓ gitleaks"; \
	else \
		echo "  ! gitleaks no instalado (opcional, solo para make git-history)"; \
	fi
	@hooks=$$(git config core.hooksPath); \
		if [ "$$hooks" = ".githooks" ]; then \
			echo "  ✓ core.hooksPath = .githooks"; \
		else \
			echo "  ! core.hooksPath = '$${hooks:-sin configurar}' (ejecuta: make hooks)"; \
		fi

##@ Preparación

install: ## Instala las dependencias de Flutter
	cd $(MOBILE) && flutter pub get

deps: install ## Alias de install

setup: install gen l10n ## Prepara un clon limpio: dependencias + código + l10n

gen: ## Genera el código con build_runner
	cd $(MOBILE) && dart run build_runner build

l10n: ## Genera las localizaciones
	cd $(MOBILE) && flutter gen-l10n

watch: ## Regenera el código al vuelo
	cd $(MOBILE) && dart run build_runner watch

fix: ## Aplica las correcciones automáticas del analyzer
	cd $(MOBILE) && dart fix --apply

##@ Calidad

format: ## Formatea lib y test (escribe)
	cd $(MOBILE) && dart format lib test

format-check: ## Verifica el formato sin escribir
	cd $(MOBILE) && dart format --output=none --set-exit-if-changed lib test

analyze: ## Analiza el proyecto y trata warnings e infos como errores
	cd $(MOBILE) && flutter analyze --fatal-warnings --fatal-infos

test: ## Corre los tests con cobertura
	cd $(MOBILE) && flutter test --coverage

coverage: test ## Genera el HTML de cobertura
	cd $(MOBILE) && genhtml coverage/lcov.info -o coverage/html
	@echo "Abre $(MOBILE)/coverage/html/index.html"

check: format analyze test ## Loop local: formatea, analiza y testea (escribe)

check-ci: format-check analyze test ## Gate de CI: verifica sin escribir

##@ Ejecución

# `.env` es local (gitignore): si existe, se pasa al compilador para que
# main.dart pueda volcar sus claves a dotenv.env sin bundlear secretos.
ENV_DEFINE = $(if $(wildcard $(MOBILE)/.env),--dart-define-from-file=.env)

run: ## Arranca la app en el dispositivo por defecto
	cd $(MOBILE) && flutter run $(ENV_DEFINE)

run-linux: ## Arranca la app en Linux
	cd $(MOBILE) && flutter run -d linux $(ENV_DEFINE)

build-apk: ## Construye el APK de release en local
	cd $(MOBILE) && flutter build apk --release

apk-install: ## Instala el APK en el dispositivo conectado (solo local)
	adb install -r $(MOBILE)/build/app/outputs/flutter-apk/app-release.apk

clean: ## Borra build/ y coverage/ de la app
	cd $(MOBILE) && rm -rf build coverage

##@ Supabase

db-start: ## Levanta la base local
	$(SUPABASE) start

db-stop: ## Detiene la base local
	$(SUPABASE) stop

db-status: ## Muestra el estado y las claves locales
	$(SUPABASE) status

db-lint: ## Revisa el esquema con el linter de Supabase
	$(SUPABASE) db lint

db-reset: ## Recrea la base local, aplica migraciones y seed
	$(SUPABASE) db reset

test-db: ## Corre los tests pgTAP
	$(SUPABASE) test db

db-check: ## DESTRUCTIVO: resetea la base local y corre los pgTAP
	$(SUPABASE) start
	$(SUPABASE) db reset
	$(SUPABASE) test db

##@ Git

hooks: ## Activa los hooks del repositorio
	git config core.hooksPath .githooks
	@echo "Hooks activos en .githooks"

commitlint: ## Valida el asunto del último commit
	@tmp=$$(mktemp); git log -1 --pretty=%B > "$$tmp"; \
		.githooks/commit-msg "$$tmp"; status=$$?; rm -f "$$tmp"; exit $$status

git-verify: ## Busca .env trackeados, secretos y errores de whitespace
	@status=0; \
	envs=$$(git ls-files | grep -E '(^|/)\.env($$|\.)' | grep -v '\.env\.example$$' || true); \
	if [ -n "$$envs" ]; then \
		echo "✗ Archivos .env trackeados:"; echo "$$envs"; status=1; \
	fi; \
	if hits=$$(git grep -nI -E '$(SECRET_PATTERN)' -- . ':(exclude).env.example' 2>/dev/null); then \
		echo "✗ Posibles secretos:"; echo "$$hits"; status=1; \
	fi; \
	if ! git diff --check; then status=1; fi; \
	if ! git diff --cached --check; then status=1; fi; \
	if [ $$status -eq 0 ]; then echo "✓ Sin secretos ni errores de whitespace"; fi; \
	exit $$status

git-history: ## Busca secretos en todo el historial (gitleaks si está)
	@if git log -p --all | grep -nE '$(SECRET_PATTERN)' \
			| grep -vE 'cambiar-por|reemplazar'; then \
		echo "✗ Posible secreto en el historial"; exit 1; \
	fi
	@if command -v gitleaks >/dev/null 2>&1; then \
		gitleaks detect --source . --log-opts="--all" --verbose; \
	else \
		echo "! gitleaks no instalado: solo se revisaron los patrones conocidos"; \
	fi

##@ Utilidades

fn-serve: ## Sirve la Edge Function con el secreto local
	@test -f supabase/functions/.env \
		|| { echo "Falta supabase/functions/.env (copiar de .env.example)"; exit 1; }
	$(SUPABASE) functions serve --env-file supabase/functions/.env

collect: ## Invoca el colector; requiere COLLECTOR_SECRET en el entorno
	@test -n "$(COLLECTOR_SECRET)" \
		|| { echo "Falta COLLECTOR_SECRET"; exit 1; }
	@curl -sS -X POST "$(FUNCTION_URL)" \
		-H "Content-Type: application/json" \
		-H "x-collector-secret: $(COLLECTOR_SECRET)"
	@echo

deploy: ## Aplica esquema y despliega la función; requiere SUPABASE_PROJECT_REF
	@test -n "$(SUPABASE_PROJECT_REF)" \
		|| { echo "Falta SUPABASE_PROJECT_REF"; exit 1; }
	$(SUPABASE) db push --project-ref "$(SUPABASE_PROJECT_REF)"
	$(SUPABASE) functions deploy collect-rates --project-ref "$(SUPABASE_PROJECT_REF)"
	@echo "Falta programar el colector: ver docs/SUPABASE_REMOTO.md §6"

drop-feature: ## Borra el slice descartable y falla si quedan imports
	@if grep -rn "features/example" apps/mobile/lib --include='*.dart' \
			| grep -v "^apps/mobile/lib/features/example/" \
			| grep -v "service_locator.config.dart"; then \
		echo "Error: quedan referencias al slice fuera de features/example."; \
		echo "Limpiá esas referencias antes de borrar el slice."; \
		exit 1; \
	fi
	@rm -rf apps/mobile/lib/features/example apps/mobile/test/features/example
	@cd $(MOBILE) && dart run build_runner build && flutter analyze
	@echo "Slice 'example' eliminado, DI regenerado y analyze en verde."
