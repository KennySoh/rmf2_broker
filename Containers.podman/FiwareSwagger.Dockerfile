FROM node:18-alpine

WORKDIR /home/node/source

RUN chown -R node:node /home/node/source
RUN npm set strict-ssl=false

COPY ./source/SharedLibrary ./SharedLibrary
COPY ./source/Applications ./Applications
COPY ./source/DriverBaseClasses ./DriverBaseClasses
COPY ./source/EventDriver ./EventDriver
COPY ./source/DatabaseDriver ./DatabaseDriver
COPY ./source/RmfNodeJsWebApp ./RmfNodeJsWebApp





COPY ./.env ./Applications/.env

WORKDIR /home/node/

RUN mkdir -p ./build/scripts
COPY ./build/scripts ./build/scripts

COPY ./package.json ./package.json

RUN npm run reinstall
RUN rm -rf ./build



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


WORKDIR /home/node/source/Fiware-Swagger

RUN npm i . --production


WORKDIR /home/node/source/Applications

CMD [ "npm", "run", "start:swagger", "--", "container" ]