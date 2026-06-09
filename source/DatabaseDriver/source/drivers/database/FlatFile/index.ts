import {DatabaseServer, ServerConfig} from "./DatabaseServer"
import {DatabaseConnection} from "../SqlServer/DataConnection"

export const Postgres = {
    DatabaseServer:DatabaseServer, DatabaseConnection
}
export type FlatFileConfig = ServerConfig;

new DatabaseServer();