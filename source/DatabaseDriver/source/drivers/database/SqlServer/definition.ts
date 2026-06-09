import { DatabaseConfig } from "@rmf/drivers/source/database/utility";

export const SQLServerDataTypeString = [
    "varchar","text","numeric","float","uniqueidentifier","datetime","int","smallint","bigint"
    ,"timestamp","nvarchar","tinyint","decimal"
] as const;

export type SqlServerDataType = typeof SQLServerDataTypeString[number];

export interface ServerConfig extends DatabaseConfig {
    userName:string
    password:string
    port:number|null,
    database:string
}