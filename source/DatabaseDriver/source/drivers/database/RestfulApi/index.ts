import {DatabaseServer, ServerConfig} from "./DatabaseServer"
import {DatabaseConnection} from "./DataConnection"

export const RestFul = {
    DatabaseServer:DatabaseServer, DatabaseConnection
}
export type RestApiConfig = ServerConfig;

new DatabaseServer();