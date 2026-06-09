import { ColumnBoolean, ColumnComplex, ColumnComplexArray, ColumnDate, ColumnDefinition, ColumnDropdown, ColumnFile, ColumnFloat, ColumnInteger, ColumnOptions, ColumnString } from "@rmf/sharedlibrary";
import { DatabaseConnection } from "./DataConnection";
import { DbDriver, DbConnection, CustomTable, TableDataDB, NumberSequence } from "@rmf/drivers";
import { TableDefinition } from "@rmf/drivers/source/database/data_driver";
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";

export interface ServerConfig extends DatabaseConfig{
    host:string,
    port:number,
    database: string,
    poolSize:number,    
    TLSCAFile:string|null,
    allowInvalidHost?:boolean
    tlsCertificateKeyFile?:string,
    tlsCertificateKeyFilePassword?:string,
    "authuser":string|null,
    "authpassword":string|null,
    authMechanism:"DEFAULT"| "GSSAPI"| "PLAIN"| "MONGODB-X509"| "MONGODB-CR"| "SCRAM-SHA-1"|"SCRAM-SHA-256"|undefined,
    authSource?:string,
    signature?:string
    protocol?:"srv"|""
}

export class DatabaseServer extends DbDriver{
    public getSchema(connection: string, schema: string, table: string): Promise<TableDefinition> {
        return new Promise((res,rej)=>{
            const c1=DbConnection.connections[connection];
            if(!c1)return rej("connection not found")
            c1.connect().then(_c=>{
                const c=_c as DatabaseConnection
                if(!c)return rej("connection not connected");
                c.schema(schema,table).then(a=>{
                    res({connection,schema:"",table, readonly:false, column: (a.columns||[]).map(x=>{ 
                        switch(x.type){
                            case "boolean":return new ColumnBoolean(x.name,x.name==="_id");
                            case "date":return new ColumnDate(x.name,x.name==="_id");
                            case "integer":return new ColumnInteger(x.name,x.name==="_id");
                            case "number":return new ColumnFloat(x.name,x.name==="_id");
                            case "object":return new ColumnComplex(x.name,[]);
                            case "arrayobj":return new ColumnComplexArray(x.name,[]);
                            case "arraystr":return new ColumnOptions(x.name,[]);
                        }
                        return new ColumnString(x.name,"multiline",undefined,x.name==="_id");
                    })});
                }).catch(rej)
            }).catch(rej);
            
        })
    }
    parseSql(sql: string): CustomTable[] {
        throw new Error("Method not implemented.");
    }
    createSql<T extends DataSchema>(table: TableDataDB<T>): string {
        throw new Error("Method not implemented.");
    }

    public _config(): ColumnDefinition[] {
        return [new ColumnString("host",undefined,260,false,{required:true}),
            new ColumnInteger("port"),
            new ColumnString("database",undefined,260,false,{required:true}),
            new ColumnInteger("poolSize"),
            new ColumnFile("TLSCAFile"),
            new ColumnBoolean("allowInvalidHost"),
            new ColumnFile("tlsCertificateKeyFile"),
            new ColumnString("tlsCertificateKeyFilePassword","password"),
            new ColumnString("authuser"),
            new ColumnString("authpassword","password"),
            new ColumnDropdown("authMechanism",["","DEFAULT", "GSSAPI", "PLAIN", "MONGODB-X509", "MONGODB-CR", "SCRAM-SHA-1","SCRAM-SHA-256"]),
            new ColumnString("authSource"),
            new ColumnString("signature"),
            new ColumnDropdown("protocol",["","srv"])
        ]
    }
    public create(name: string, config: ServerConfig): Promise<DbConnection> {
        return Promise.resolve(new DatabaseConnection(name,this,config));
    }
    public getName(s: string): { schema: string | null; table: string; } {
        return {schema:null,table:s}
    }
    public name(): string {
        return "MongoDB"
    }
    get IsFixSchema(): boolean {
        return false;
    }
    constructor( ){
        super(()=>new NumberSequence("P",1),(s)=>`"${s}"`,(s,t)=>t);
    }
    

    
}