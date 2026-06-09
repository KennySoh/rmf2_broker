import {DatabaseDriver} from "./DatabaseServer"
import {DatabaseConnection} from "../SqlServer/DataConnection"
import {ServerConfig} from "./definition"

export const Postgres = {
    DatabaseServer:DatabaseDriver, DatabaseConnection
}
export type PostgresConfig = ServerConfig;
new DatabaseDriver();