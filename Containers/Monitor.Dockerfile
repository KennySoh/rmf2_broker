FROM node:18-alpine

WORKDIR /home/node/source

RUN chown -R node:node /home/node/source
RUN npm set strict-ssl=false


COPY ./source/SharedLibrary ./SharedLibrary
COPY ./source/Monitoring ./Applications

COPY ./.env ./Applications/.env
COPY ./services.json ./Applications/services.json

WORKDIR /home/node/



RUN rm -rf ./build

WORKDIR /home/node/source/Applications

RUN npm install .
RUN npm install env-cmd cross-env

CMD [ "npm", "run", "start"]
