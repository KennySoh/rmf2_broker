FROM mctdis/rmf-base

ARG PORT=4000
ARG NAME=DataConnector
ARG LOGGER=localhost
ARG BUILD=TEMP



ENV PORT=$PORT
ENV APP_NAME=${NAME}
ENV LOGGER=${LOGGER}

EXPOSE ${PORT_CONNECTOR}



WORKDIR /home/node/source

COPY ./source/DataConnectors ./DataConnectors


WORKDIR /home/node/source/DataConnectors

RUN npm i . --production


WORKDIR /home/node/source/Applications

CMD [ "npm", "run", "start:v1", "--", "container" ]
