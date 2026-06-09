
import { ColumnDefinition, ColumnString, ColumnInteger, ColumnFile, ColumnBoolean, ColumnComplex, ColumnDropdown, ColumnOptions, ComplexModel, ColumnDate, ColumnFloat } from "@rmf/sharedlibrary"
import { DatabaseConnection } from "./DataConnection";
import { DbDriver, DbConnection, NumberSequence, TableDataDB } from "@rmf/drivers";
import { TableDefinition } from "@rmf/drivers/source/database/data_driver";


export type ServerConfig = {
    auth:{
        userId:string
        password:string
        authUrl:string|null,
        ClientId:string|null,
        ClientSecret:string|null,
        scope:string|null
        Interval:number|null    
    }
    host:string
    callback: string|null,
    headers:KeyValuePair<string>|null
    body:string|null
    method:"get"|"post"|"delete"|"put"|"patch"|null
}

export class DatabaseServer extends DbDriver {
    public getSchema(connection: string, schema: string, table: string): Promise<TableDefinition> {
        const conn = DbConnection.connections[connection];
        if(!conn)return Promise.reject("no connection");
        return new Promise(res=>{
            conn.raw_search("select * from a",new NumberSequence()).then(x=>{
                const c=(x?.column||[]).map(e=>{
                    switch(e.type){
                        case "boolean":return new ColumnBoolean(e.name);
                        case "date":return new ColumnDate(e.name);
                        case "integer":return new ColumnInteger(e.name);
                        case "number":return new ColumnFloat(e.name);
                        case "string":return new ColumnString(e.name,"string")
                        case "array":return new ColumnOptions(e.name,[])
                        case "object":return new ColumnComplex(e.name,[])
                    }
                })
                return res({connection, table, schema, readonly:true, column:c});
            })
        });
    }
    public getName(s: string): { schema: string | null; table: string; } {
        return {schema:"master",table:"table01"}
    }
    createSql<T extends DataSchema>(table: TableDataDB<T>): string {
        return "";
    }
    static instance: DatabaseServer
    public _config() {
        return [
            new ComplexModel("auth",{
                child:[
                    new ColumnString("userId"),
                    new ColumnString("password","password"),
                    new ColumnString("authUrl"),
                    new ColumnString("ClientId"),
                    new ColumnString("ClientSecret"),
                    new ColumnInteger("Interval")
                ]
            }),
            new ColumnString("scope"),
            new ColumnComplex("headers",[]),
            new ColumnString("body","multiline"),
            new ColumnDropdown("method",["get","post","delete","put","patch"]),
            new ColumnString("callback","multiline")
         ]
    }
    
    
    constructor(){
        super(()=>new NumberSequence("P",1),(s)=>`"${s}"`,(s,t)=>`"${s}"."${t}]"`);
        DatabaseServer.instance = this;
    }
    name(): string {    return "RestApi"  }

    parseSql(sql:string){
        return [];
    }
    create(name: string, config:ServerConfig): Promise<DbConnection> {
        return new Promise((res,rej)=>{
            const d = new DatabaseConnection(name,this,config);
            d.initiate().then(ok=>{
                res(d);
            })
        })
    }
}