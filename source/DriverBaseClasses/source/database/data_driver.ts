import { ColumnBase, ColumnDefinition, ColumnString, ComplexModel } from "@rmf/sharedlibrary";
import { CustomTable, TableDataDB } from "./data_table";
import { DatabaseConfig, iSequence } from "./utility";
import { DbConnection } from "./data_connection";

export type TableDefinition = {
    connection:string, schema:string, table:string, column: ColumnDefinition[], readonly: boolean
}

export abstract class DbDriver {
    static drivers : {[key:string]: DbDriver} = {};
    constructor(seq: ()=>iSequence, callback:(s:string)=>string, table:(schema:string,name:string)=>string){
       if(DbDriver.drivers[this.name()])throw new Error("Database drivers already registered <"+this.name());
        DbDriver.drivers[this.name()] = this;
        this.sequence = seq;
        this.callback = callback;
        this.table = table;
    }
    abstract parseSql(sql:string):CustomTable[];
    abstract createSql<T extends DataSchema>(table:TableDataDB<T>):string
    protected abstract _config():(ColumnDefinition|ComplexModel)[]
    public config():(ColumnDefinition|ComplexModel)[]{
        return [new ColumnString("host","string",512,undefined,{required:true}),...this._config()];
    }
    public initiate: null | ((name:string, config: DatabaseConfig,buffers:KeyValuePair<Buffer>)=>Promise<void> )= null;
    public abstract create(name:string, config: DatabaseConfig):Promise<DbConnection> 
    public connect(config: DatabaseConfig):Promise<DbConnection> {
        const conn = this.create("",config);
        return new Promise((res,rej)=>{
            conn.then(x=>{
                x.connect().then(x=>{
                    x ? res(x): rej(new Error("unable to connect"));
                }).catch(rej);
            }).catch(rej);
        })
    }
    public abstract getName(s:string):{schema:string|null, table:string}
    public abstract name():string 
    public sequence: ()=>iSequence;
    public callback:(s:string)=>string
    public table: (schema:string,name:string)=>string

    public abstract getSchema(connection:string, schena:string,table:string):Promise<TableDefinition>;
    
}