FROM nginx:alpine

WORKDIR /etc/nginx
COPY ./nginx.conf ./conf.d/default.conf
EXPOSE ${PORT_PROXY}
ENTRYPOINT [ "nginx" ]
CMD [ "-g", "daemon off;" ]