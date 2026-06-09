ARG PWD=postgres

ARG  IMAGE_NAME=postgis/postgis
ARG  IMAGE_TAG=latest
FROM ${IMAGE_NAME}:${IMAGE_TAG}


COPY "./postgres.sql" "/docker-entrypoint-initdb.d"


EXPOSE ${PORT_POSTGRES}