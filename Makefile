NAME = inception

all: prepare build up

prepare:
	@mkdir -p /home/hoel-mos/data/wordpress
	@mkdir -p /home/hoel-mos/data/mariadb
	

build: prepare
	docker compose -f srcs/docker-compose.yml build

up: prepare
	docker compose -f srcs/docker-compose.yml up -d --build

down:
	docker compose -f srcs/docker-compose.yml down

clean:
	docker compose -f srcs/docker-compose.yml down --volumes --rmi all

fclean: clean
	sudo rm -rf /home/hoel-mos/data/wordpress /home/hoel-mos/data/mariadb

re: fclean all

.PHONY: all prepare build up down clean fclean re
