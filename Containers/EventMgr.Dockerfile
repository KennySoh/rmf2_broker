FROM mctdis/rmf-base


ARG PORT=4000
ARG NAME=DataConnector
ARG LOGGER=localhost
ARG BUILD=temp

ENV PORT=$PORT
ENV APP_NAME=${NAME}
ENV LOGGER=${LOGGER}

EXPOSE ${PORT_EVENT_MGR}

WORKDIR /home/node/source

COPY ./source/EventManager ./EventManager


WORKDIR /home/node/source/EventManager

RUN npm i . --production


WORKDIR /home/node/source/Applications


CMD [ "npm", "run", "start:event"]
