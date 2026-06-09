FROM mctdis/rmf-base


ARG PORT=4000
ARG NAME=Swagger
ARG LOGGER=#
ARG BUILD=temp

ENV APP_NAME=${NAME}
ENV PORT=${PORT}
ENV LOGGER=${LOGGER}

EXPOSE ${PORT}

WORKDIR /home/node/source

COPY ./source/Fiware-Swagger ./Fiware-Swagger

COPY ./services.json /home/node/source/Applications/services.json

WORKDIR /home/node/source/Fiware-Swagger

RUN npm i . --production


WORKDIR /home/node/source/Applications

CMD [ "npm", "run", "start:swagger", "--", "container" ]