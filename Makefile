# Makefile для управления сборкой Docker-образов PHP

# --- Основные переменные ---
REGISTRY ?= registry.gitlab.com
NAMESPACE ?= php
# Доступные версии PHP
PHP_VERSIONS ?= 8.2 8.3
# Доступные базовые образы
BASES ?= alpine debian
# Доступные окружения
TARGETS ?= dev prod
# Варианты с расширениями
VARIANTS ?= standard ioncube

# --- Переменные для сборки ---
BUILD_DATE ?= $(shell date -u +"%Y-%m-%dT%H:%M:%SZ")
VCS_REF ?= $(shell git rev-parse --short HEAD)
VCS_URL ?= $(shell git config --get remote.origin.url || echo "unknown")
DOCKER_BUILD_PLATFORM ?= linux/arm64/v8,linux/amd64

# --- Параметры сборки ---
DOCKER_BUILDX_BUILDER ?= php-builder
DOCKER_BUILDX_OPTS ?= --platform $(DOCKER_BUILD_PLATFORM)

# --- Список всех образов ---
# Стандартные образы
STANDARD_IMAGES := $(foreach php,$(PHP_VERSIONS),$(foreach base,$(BASES),$(foreach target,$(TARGETS),$(php)-fpm-$(base)-$(target))))
# Образы с IonCube
IONCUBE_IMAGES := $(foreach php,$(PHP_VERSIONS),$(foreach base,$(BASES),$(foreach target,$(TARGETS),$(php)-fpm-$(base)-$(target)-ioncube)))
# Все образы
IMAGES := $(STANDARD_IMAGES) $(IONCUBE_IMAGES)

# --- Основные цели ---

# Показать помощь
.PHONY: help
help:
	@echo "PHP Docker Build Makefile"
	@echo ""
	@echo "Основные команды:"
	@echo "  make build-all               # Собрать все образы (стандартные и IonCube)"
	@echo "  make build-standard          # Собрать только стандартные образы"
	@echo "  make build-ioncube           # Собрать только образы с IonCube"
	@echo "  make build PHP=8.3 BASE=alpine TARGET=dev  # Собрать конкретный образ"
	@echo "  make build-with-ioncube PHP=8.3 BASE=alpine TARGET=dev  # Собрать образ с IonCube"
	@echo "  make test-all                # Тестировать все образы"
	@echo "  make test PHP=8.3 BASE=alpine TARGET=prod  # Тестировать конкретный образ"
	@echo "  make push-all                # Отправить все образы в registry"
	@echo "  make push PHP=8.3 BASE=alpine TARGET=dev   # Отправить конкретный образ"
	@echo "  make clean                   # Удалить все созданные образы"
	@echo ""
	@echo "Переменные:"
	@echo "  REGISTRY=$(REGISTRY)"
	@echo "  NAMESPACE=$(NAMESPACE)"
	@echo "  PHP_VERSIONS=$(PHP_VERSIONS)"
	@echo "  BASES=$(BASES)"
	@echo "  TARGETS=$(TARGETS)"
	@echo "  VARIANTS=$(VARIANTS)"
	@echo "  DOCKER_BUILD_PLATFORM=$(DOCKER_BUILD_PLATFORM)"
	@echo ""
	@echo "Примеры:"
	@echo "  make build PHP=8.3 BASE=alpine TARGET=dev"
	@echo "  make build-with-ioncube PHP=8.3 BASE=debian TARGET=prod"
	@echo "  make build-all REGISTRY=myregistry.com NAMESPACE=myapp"
	@echo "  make test PHP=8.3 BASE=alpine TARGET=prod"

# Подготовить buildx
.PHONY: prepare
prepare:
	@echo "🔧 Подготовка Docker buildx..."
	@docker buildx create --name $(DOCKER_BUILDX_BUILDER) --use 2>/dev/null || docker buildx use $(DOCKER_BUILDX_BUILDER)
	@mkdir -p ./build_env
	@echo "BUILD_DATE=$(BUILD_DATE)" > ./build_env/build_info.env
	@echo "VCS_REF=$(VCS_REF)" >> ./build_env/build_info.env
	@echo "VCS_URL=$(VCS_URL)" >> ./build_env/build_info.env
	@echo "✅ Buildx настроен, конфигурация сохранена в ./build_env/build_info.env"

# Собрать все образы
.PHONY: build-all
build-all: build-standard build-ioncube
	@echo "✅ Все образы собраны!"

# Собрать только стандартные образы
.PHONY: build-standard
build-standard: prepare
	@echo "🚀 Сборка стандартных образов..."
	@for image in $(STANDARD_IMAGES); do \
		make build-one IMAGE=$$image; \
	done
	@echo "✅ Стандартные образы собраны!"

# Собрать только образы с IonCube
.PHONY: build-ioncube
build-ioncube: prepare
	@echo "🚀 Сборка образов с IonCube..."
	@for image in $(IONCUBE_IMAGES); do \
		make build-ioncube-one IMAGE=$$image; \
	done
	@echo "✅ Образы с IonCube собраны!"

# Собрать один образ (внутреннее использование)
.PHONY: build-one
build-one:
	@echo "🔨 Сборка образа $(IMAGE)..."
	$(eval PHP_VERSION=$(firstword $(subst -, ,$(IMAGE))))
	$(eval BASE=$(word 3, $(subst -, ,$(IMAGE))))
	$(eval TARGET=$(word 4, $(subst -, ,$(IMAGE))))
	@echo "  PHP: $(PHP_VERSION), Base: $(BASE), Target: $(TARGET)"
	@docker buildx build $(DOCKER_BUILDX_OPTS) \
		--file ./$(PHP_VERSION)/Dockerfile.$(BASE) \
		--target $(TARGET) \
		--build-arg BUILD_DATE="$(BUILD_DATE)" \
		--build-arg VCS_REF="$(VCS_REF)" \
		--build-arg VCS_URL="$(VCS_URL)" \
		--build-arg PHP_VERSION="$(PHP_VERSION)" \
		--build-arg TARGETPLATFORM="$(DOCKER_BUILD_PLATFORM)" \
		--label "org.opencontainers.image.created=$(BUILD_DATE)" \
		--label "org.opencontainers.image.revision=$(VCS_REF)" \
		--label "org.opencontainers.image.source=$(VCS_URL)" \
		--label "php.version=$(PHP_VERSION)" \
		--label "environment=$(TARGET)" \
		--label "ioncube.enabled=false" \
		--tag $(REGISTRY)/$(NAMESPACE):$(IMAGE) \
		--load \
		.
	@echo "✅ Образ $(REGISTRY)/$(NAMESPACE):$(IMAGE) собран"

# Собрать один образ с IonCube (внутреннее использование)
.PHONY: build-ioncube-one
build-ioncube-one:
	@echo "🔨 Сборка образа с IonCube $(IMAGE)..."
	$(eval PHP_VERSION=$(firstword $(subst -, ,$(IMAGE))))
	$(eval BASE=$(word 3, $(subst -, ,$(IMAGE))))
	$(eval TARGET=$(word 4, $(subst -, ,$(IMAGE))))
	@echo "  PHP: $(PHP_VERSION), Base: $(BASE), Target: $(TARGET), IonCube: enabled"
	@docker buildx build $(DOCKER_BUILDX_OPTS) \
		--file ./$(PHP_VERSION)/Dockerfile.$(BASE)-ioncube \
		--target $(TARGET) \
		--build-arg BUILD_DATE="$(BUILD_DATE)" \
		--build-arg VCS_REF="$(VCS_REF)" \
		--build-arg VCS_URL="$(VCS_URL)" \
		--build-arg PHP_VERSION="$(PHP_VERSION)" \
		--build-arg TARGETPLATFORM="$(DOCKER_BUILD_PLATFORM)" \
		--label "org.opencontainers.image.created=$(BUILD_DATE)" \
		--label "org.opencontainers.image.revision=$(VCS_REF)" \
		--label "org.opencontainers.image.source=$(VCS_URL)" \
		--label "php.version=$(PHP_VERSION)" \
		--label "environment=$(TARGET)" \
		--label "ioncube.enabled=true" \
		--tag $(REGISTRY)/$(NAMESPACE):$(IMAGE) \
		--load \
		.
	@echo "✅ Образ $(REGISTRY)/$(NAMESPACE):$(IMAGE) собран"

# Собрать образ с указанными параметрами
.PHONY: build
build: prepare
	@if [ -z "$(PHP)" ] || [ -z "$(BASE)" ] || [ -z "$(TARGET)" ]; then \
		echo "❌ Необходимо указать PHP, BASE и TARGET"; \
		echo "Пример: make build PHP=8.3 BASE=alpine TARGET=dev"; \
		exit 1; \
	fi
	@IMAGE="$(PHP)-fpm-$(BASE)-$(TARGET)" make build-one

# Собрать образ с IonCube с указанными параметрами
.PHONY: build-with-ioncube
build-with-ioncube: prepare
	@if [ -z "$(PHP)" ] || [ -z "$(BASE)" ] || [ -z "$(TARGET)" ]; then \
		echo "❌ Необходимо указать PHP, BASE и TARGET"; \
		echo "Пример: make build-with-ioncube PHP=8.3 BASE=alpine TARGET=dev"; \
		exit 1; \
	fi
	@IMAGE="$(PHP)-fpm-$(BASE)-$(TARGET)-ioncube" make build-ioncube-one

# Тестировать все образы
.PHONY: test-all
test-all:
	@echo "🧪 Тестирование всех образов..."
	@for image in $(IMAGES); do \
		make test-one IMAGE=$$image || exit 1; \
	done
	@echo "✅ Все тесты пройдены!"

# Тестировать один образ (внутреннее использование)
.PHONY: test-one
test-one:
	@echo "🔍 Тестирование образа $(IMAGE)..."
	$(eval PHP_VERSION=$(firstword $(subst -, ,$(IMAGE))))
	@docker run --rm $(REGISTRY)/$(NAMESPACE):$(IMAGE) php -v | grep -q "PHP $(PHP_VERSION)" || { echo "❌ Неверная версия PHP!"; exit 1; }
	@echo "   ✓ Версия PHP проверена"
	
	@echo "   Проверка расширений PHP..."
	@for ext in pdo pdo_mysql gd xml zip intl bcmath pcntl calendar redis; do \
		docker run --rm $(REGISTRY)/$(NAMESPACE):$(IMAGE) php -m | grep -qi "$$ext" || { echo "❌ Расширение $$ext не найдено!"; exit 1; }; \
		echo "   ✓ Расширение $$ext найдено"; \
	done
	
	@echo "   Проверка Composer..."
	@docker run --rm $(REGISTRY)/$(NAMESPACE):$(IMAGE) composer --version > /dev/null || { echo "❌ Composer не работает!"; exit 1; }
	@echo "   ✓ Composer работает"
	
	# Проверка IonCube только для образов с суффиксом -ioncube
	@if echo "$(IMAGE)" | grep -q "ioncube$$"; then \
		echo "   Проверка IonCube Loader..."; \
		docker run --rm $(REGISTRY)/$(NAMESPACE):$(IMAGE) php -m | grep -qi "ioncube" || { echo "❌ IonCube Loader не найден!"; exit 1; }; \
		echo "   ✓ IonCube Loader найден"; \
	fi
	
	@echo "   Проверка прав доступа..."
	@mkdir -p .tmp_test
	@docker run --rm -v "$(CURDIR)/.tmp_test:/var/www/test" $(REGISTRY)/$(NAMESPACE):$(IMAGE) sh -c \
		"mkdir -p /var/www/test && touch /var/www/test/testfile.txt && echo 'test' > /var/www/test/testfile.txt" || { echo "❌ Ошибка доступа к файловой системе!"; exit 1; }
	@test -f .tmp_test/testfile.txt || { echo "❌ Тестовый файл не создан!"; exit 1; }
	@grep -q "test" .tmp_test/testfile.txt || { echo "❌ Тестовый файл имеет неверное содержимое!"; exit 1; }
	@rm -rf .tmp_test
	@echo "   ✓ Проверка прав доступа успешна"
	
	@echo "✅ Образ $(REGISTRY)/$(NAMESPACE):$(IMAGE) прошел тестирование"

# Тестировать образ с указанными параметрами
.PHONY: test
test:
	@if [ -z "$(PHP)" ] || [ -z "$(BASE)" ] || [ -z "$(TARGET)" ]; then \
		echo "❌ Необходимо указать PHP, BASE и TARGET"; \
		echo "Пример: make test PHP=8.3 BASE=alpine TARGET=prod"; \
		exit 1; \
	fi
	@IMAGE="$(PHP)-fpm-$(BASE)-$(TARGET)" make test-one

# Отправить все образы в registry
.PHONY: push-all
push-all:
	@echo "📦 Отправка всех образов в registry $(REGISTRY)..."
	@docker login $(REGISTRY) || { echo "❌ Ошибка авторизации в registry!"; exit 1; }
	@for image in $(IMAGES); do \
		make push-one IMAGE=$$image || exit 1; \
	done
	@echo "✅ Все образы отправлены в registry!"

# Отправить один образ (внутреннее использование)
.PHONY: push-one
push-one:
	@echo "📤 Отправка образа $(IMAGE) в registry..."
	@docker push $(REGISTRY)/$(NAMESPACE):$(IMAGE) || { echo "❌ Ошибка отправки образа!"; exit 1; }
	@echo "✅ Образ $(REGISTRY)/$(NAMESPACE):$(IMAGE) отправлен"

# Отправить образ с указанными параметрами
.PHONY: push
push:
	@if [ -z "$(PHP)" ] || [ -z "$(BASE)" ] || [ -z "$(TARGET)" ]; then \
		echo "❌ Необходимо указать PHP, BASE и TARGET"; \
		echo "Пример: make push PHP=8.3 BASE=alpine TARGET=dev"; \
		exit 1; \
	fi
	@IMAGE="$(PHP)-fpm-$(BASE)-$(TARGET)" make push-one

# Полный процесс: сборка, тестирование и отправка
.PHONY: all
all: build-all test-all push-all

# Удалить созданные образы
.PHONY: clean
clean:
	@echo "🧹 Очистка образов..."
	@for image in $(IMAGES); do \
		docker rmi $(REGISTRY)/$(NAMESPACE):$$image 2>/dev/null || true; \
	done
	@rm -rf ./build_env
	@echo "✅ Очистка завершена"

# Просканировать образы на уязвимости
.PHONY: scan-all
scan-all:
	@echo "🔍 Сканирование всех образов на уязвимости..."
	@command -v trivy >/dev/null 2>&1 || { echo "❌ Trivy не установлен! Установите: https://aquasecurity.github.io/trivy/"; exit 1; }
	@for image in $(IMAGES); do \
		echo "   Сканирование образа $(REGISTRY)/$(NAMESPACE):$$image..."; \
		trivy image --severity HIGH,CRITICAL $(REGISTRY)/$(NAMESPACE):$$image || true; \
	done
	@echo "✅ Сканирование завершено"

# Сканировать конкретный образ
.PHONY: scan
scan:
	@if [ -z "$(PHP)" ] || [ -z "$(BASE)" ] || [ -z "$(TARGET)" ]; then \
		echo "❌ Необходимо указать PHP, BASE и TARGET"; \
		echo "Пример: make scan PHP=8.3 BASE=alpine TARGET=prod"; \
		echo "Пример с IonCube: make scan PHP=8.3 BASE=alpine TARGET=prod IONCUBE=true"; \
		exit 1; \
	fi
	$(eval SUFFIX=$(if $(IONCUBE),-ioncube,))
	@echo "🔍 Сканирование образа $(PHP)-fpm-$(BASE)-$(TARGET)$(SUFFIX)..."
	@command -v trivy >/dev/null 2>&1 || { echo "❌ Trivy не установлен! Установите: https://aquasecurity.github.io/trivy/"; exit 1; }
	@trivy image --severity HIGH,CRITICAL $(REGISTRY)/$(NAMESPACE):$(PHP)-fmp-$(BASE)-$(TARGET)$(SUFFIX) || true
	@echo "✅ Сканирование завершено"

# Показать список всех образов
.PHONY: list-images
list-images:
	@echo "Стандартные образы:"
	@for image in $(STANDARD_IMAGES); do echo "  - $$image"; done
	@echo ""
	@echo "Образы с IonCube:"
	@for image in $(IONCUBE_IMAGES); do echo "  - $$image"; done

# По умолчанию показываем помощь
.DEFAULT_GOAL := help