import { ColumnDefinition, ColumnString, ColumnFile, ColumnBoolean, ColumnComplex, ColumnDropdown } from "@rmf/sharedlibrary";
import { DatabaseConnection } from "./DataConnection";
import { DbDriver, DbConnection, NumberSequence, TableDataDB } from "@rmf/drivers";
import { TableDefinition } from "@rmf/drivers/source/database/data_driver";

export type ServerConfig = {
    host:string
    file:string,
    header:boolean,
    delimiter:string
    config: string
}
export const SCHEMA:string="master", TABLE="table01"

export class DatabaseServer extends DbDriver {
    public getSchema(connection:string, schema:string,table:string):Promise<TableDefinition>{
        return new Promise((res,rej)=>{
            const c=DbConnection.connections[connection];
            if(!c)return rej("connection not found");
            c.raw_search("select * from table",new NumberSequence()).then(d=>{
                res({
                    connection,schema:SCHEMA,table:TABLE,column:(d?.column||[]).map(x=>new ColumnString(x.name,"multiline")),readonly:true
                })
            })
        })
    }
    public getName(s: string): { schema: string | null; table: string; } {
        return {schema:SCHEMA,table:TABLE}
    }
    createSql<T extends DataSchema>(table: TableDataDB<T>): string {
        return "";
    }
    static instance: DatabaseServer
    public _config(): ColumnDefinition[] {
        return [
            new ColumnFile("file",{required:true}),
            new ColumnBoolean("header"),
            new ColumnString("delimiter"),
            new ColumnComplex("config",[],undefined,{description:"column type json, {column_name: integer|number|date|string}",meta:null})
         ]
    }
    
    
    constructor(){
        super(()=>new NumberSequence("P",1),(s)=>`[${s}]`,(s,t)=>`[${s}].[${t}]`);
        DatabaseServer.instance = this;
    }
    name(): string {    return "FlatFile"  }

    parseSql(sql:string){
        return [];
    }
    create(name: string, config:ServerConfig): Promise<DbConnection> {
        return new Promise((res,rej)=>{
            const d = new DatabaseConnection(name,this,config);
            res(d);
        })
    }
}