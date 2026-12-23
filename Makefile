export DATA_DIR ?= $(HOME)/data

all: up

prepare:
	@mkdir -p "$(DATA_DIR)/wordpress" "$(DATA_DIR)/mariadb"

build: prepare
	docker compose -f srcs/docker-compose.yml build

up: prepare
	docker compose -f srcs/docker-compose.yml up -d --build

down:
	docker compose -f srcs/docker-compose.yml down

clean:
	docker compose -f srcs/docker-compose.yml down --rmi all

fclean: clean
	docker compose -f srcs/docker-compose.yml down --volumes

re: fclean
	$(MAKE) up

.PHONY: all prepare build up down clean fclean re
