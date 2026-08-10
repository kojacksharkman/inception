NAME = inception

all: prepare build up

prepare:
	@mkdir -p /home/hoel-moss/data/wordpress
	@mkdir -p /home/hoel-moss/data/mariadb

build:
	docker compose -f srcs/docker-compose.yml build

up:
	docker compose -f srcs/docker-compose.yml up -d

down:
	docker compose -f srcs/docker-compose.yml down

clean:
	docker compose -f srcs/docker-compose.yml down --volumes --rmi all

fclean: clean
	sudo rm -rf /home/hoel-moss/data/wordpress/*
	sudo rm -rf /home/hoel-moss/data/mariadb/*

re: fclean all

.PHONY: all prepare build up down clean fclean re
