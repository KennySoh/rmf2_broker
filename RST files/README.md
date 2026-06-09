# Source Code structure for IOCS

IOCS was written in Typescript (NodeJS) for high performance web middleware. Please refer to the setting up with source code for detailed compilation of source code to nodeJS modules. 

# File structures for Containers

All IOCS containers and dependencies' configuration files are kept in Containers folder.

# Building containers for IOCS

In order to build the containers for IOCS, user will first need to create the base image from source code. To build the base image, run the following 

```
docker  build -f ./Containers/rmf-base.Dockerfile . -t mctdis/rmf-base
```


To run all services for orion context broker in development mode
```
docker compose up -d
```

To run all services for orion context broker in hardened mode (i.e. only APIs are exposed to the client systems)
```
docker compose up -f compose.prod.yaml -d
```


All containers are running in network rmf_development_rmf-network

# Docker Containers

Below is a comprehensive list of containers in this deployment along with their port configurations and descriptions.

| Container Name | Service | Description | Internal Port | Exposed Port | Dependencies |
|---------------|---------|-------------|---------------|--------------|--------------|
| N/A | scorpio | NGSI-LD Context broker | 9090 | 9090 | postgres |
| N/A | postgres | PostgreSQL Database | 5432 | 5432 | none |
| rproxy | nginxproxy | Nginx Reverse Proxy | 8889 | 9999 | scorpio, orion |
| rmf_proxy | proxy | RMF Proxy Service | 4204 | 8003 | mongodb, rabbitmq, redis |
| N/A | redis | Redis Cache (optional)| 6379 | 6379 | none |
| rmf-mongodb | mongodb | MongoDB Database (optional) | 27017 | 27016 | none |
| orion | orion | FIWARE Orion Context Broker | 1026 | 1026 | mongodb |
| N/A | rabbitmq | RabbitMQ Message Broker | 5672, 15672 | 5672, 15672 | none |
| evt_mgr | eventmgr | Event Manager Service | 4203 | 8002 | redis, mongodb, rabbitmq |
| it_connector | it-connector | IT Connector Service | 4201 | 8001 | redis, mongodb, rabbitmq |
| rmf-swagger | rmf-swagger | Swagger Documentation | 4200 | 8000 | mongodb, rabbitmq, orion, scorpio, it-connector |
| rmf-logger | rmf-logger | Logging Service | 4205 | 8004 | redis, mongodb, rabbitmq |
| N/A | postgres-loggers | Logger Database | 5431 | 5431 | none |

## Volume Mounts

| Service | Mount Path |
|---------|------------|
| postgres | `./data_volume/postgres:/var/lib/postgresql/data` |
| mongodb | `./data_volume/mongodb:/data/db` |
| postgres-loggers | `./data_volume/logger:/var/lib/postgresql/data` |

## Network Configuration

All services are connected to the `rmf-network` network with the following aliases:

| Service | Network Alias |
|---------|---------------|
| mongodb | mongodb |
| orion | ngsi_v2 |
| scorpio | ngsi_ld |
| rabbitmq | rabbitmq |
| postgres | postgres |
| nginx proxy | proxy |
| redis | redis |
| it-connector | it_connector |
| rmf-swagger | swagger |
| eventmgr | event_mgr |
| rmf_proxy | rmf_proxy |
| rmf-logger | rmf_logger |

## Database Configurations

### PostgreSQL
- User: ngb
- Database: ngb

### MongoDB
- Database: RMF_DATA_CONFIG
- Application Logs DB: APPLICATION_LOGS

## Web Endpoints

| Service | Endpoint |
|---------|----------|
| RabbitMQ Admin | / |
| Event Manager | /docs |
| Swagger | /docs |
| IT Connector | /docs |

## Health Checks

Several services implement health checks for reliability:

- **postgres**: Checks database readiness every 10s
- **mongodb**: Pings admin command every 5s
- **redis**: Checks connection using ping increment
- **rabbitmq**: Runs diagnostics ping every 10s
- **orion**: Checks HTTP endpoint every 10s
- **it-connector**: Checks docs endpoint every 10s
- **rmf-swagger**: Checks HTTP endpoint every 10s
- **rmf-logger**: Checks docs endpoint every 10s
- **postgres-loggers**: Checks database readiness every 10s

The development portal can be accessed via "http://localhost:8000"

```
docker run [-p <PORT>] [-e <Environment>] --net rmf_development_rmf-network [--ip XXX.XXX.XXX.XXX] <Your Container Name>
```