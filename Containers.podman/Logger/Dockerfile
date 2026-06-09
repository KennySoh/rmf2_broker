ARG  IMAGE_NAME=postgres
ARG  IMAGE_TAG=latest
FROM ${IMAGE_NAME}:${IMAGE_TAG}


COPY "./postgres.sql" "/docker-entrypoint-initdb.d/"


EXPOSE ${PORT_POSTGRES}
