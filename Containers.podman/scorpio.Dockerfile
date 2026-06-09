FROM scorpiobroker/all-in-one-runner:java-latest

RUN apt-get update && apt-get install -q -y curl

HEALTHCHECK --interval=60s --timeout=5s --start-period=10s \
            # Note we cannot use GET /version for healthchecking as that operation is working even in the case
            # the database is down. In this sense, GET /v2/entities is better, as it touches database
            CMD curl --fail -X GET http://localhost:9090/ngsi-ld/v1/types || exit 1