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



