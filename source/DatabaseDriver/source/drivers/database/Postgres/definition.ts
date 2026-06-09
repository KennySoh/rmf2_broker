import { DatabaseConfig } from "@rmf/drivers/source/database/utility";


export const PostgresDataTypeString = [
    "boolean","bigint","bit","char","int","smallint","integer","tinyint","numeric","decimal","smallmoney","money","float","double","real","date","timestamp","timestamp",
    "character","cstring","varchar","jsonb","json"
] as const;

export type PostgresDataType = typeof PostgresDataTypeString[number];

export interface ServerConfig extends DatabaseConfig {
    userName:string
    password:string
    port:number|null,
    database:string
}