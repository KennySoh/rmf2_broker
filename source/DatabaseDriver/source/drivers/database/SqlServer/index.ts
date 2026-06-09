import {DatabaseServer} from "./DatabaseServer"
import {DatabaseConnection} from "./DataConnection"
import {ServerConfig} from "./definition"

export const SqlServer = {
    DatabaseServer, DatabaseConnection
}
export type SqlServerConfig = ServerConfig;

new DatabaseServer();