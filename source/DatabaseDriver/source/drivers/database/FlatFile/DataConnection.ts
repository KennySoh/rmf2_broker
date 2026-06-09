import { ColumnDate, ColumnFloat, ColumnInteger, ColumnString, find, getLog, isGroupFilter } from "@rmf/sharedlibrary"
import { DatabaseServer, SCHEMA, ServerConfig, TABLE } from "./DatabaseServer"
import fs from "fs"
import path from "path"


import {Worker} from "worker_threads"
import { getRoot } from "../../../root";
import { DbConnection, DbDriver,parseStatement, TableDataDB } from "@rmf/drivers"
import { DbTransact, iSequence } from "@rmf/drivers/source/database/utility"

const logger=getLog();

class TempDB extends TableDataDB<any> {
    constructor(name: string, column:{name:string, type:"integer"|"number"|"date"|"string"}[]){
        super(name,name+".table01","master",true,true,column.map(x=>{
            switch(x.type){
                case "date":return new ColumnDate(x.name);
                case "integer":return new ColumnInteger(x.name);
                case "number":return new ColumnFloat(x.name);
                case "string":return new ColumnString(x.name,"string");
            }
        }))
    }
    change(column:{name:string, type:"integer"|"number"|"date"|"string"}[]){
        this._columns = column.map(x=>{
            switch(x.type){
                case "date":return new ColumnDate(x.name);
                case "integer":return new ColumnInteger(x.name);
                case "number":return new ColumnFloat(x.name);
                case "string":return new ColumnString(x.name,"string");
            }
        })
    }
}

export class DatabaseConnection extends DbConnection {
    static inst : KeyValuePair<TempDB> = {};
    column: {name:string, type:"integer"|"number"|"date"|"string"}[] = [];
    dispose(): Promise<void> {
        return new Promise(res=>{
            fs.rmdir("./data/"+this.name,{recursive:true},()=>{
                delete DatabaseConnection.inst[this.name]
                delete TableDataDB.all_instances[ `${SCHEMA}.${TABLE}`];
                res();
            })
        })
    }
    get type(): string {
        return "FlatFile"
    }
    constructor(name:string, driver: DbDriver, config:ServerConfig,noRegister?:boolean){
        super(name,driver,config,noRegister);
        this._config = config;
        try{
            const d = fs.readFileSync("./data/"+this.name+"/config_file",{encoding:"utf-8"});
            const he = d.indexOf("\n");
            const _u=(he>0?d.substring(0,he).trim():d).split(config.delimiter);
            const u = config.header ? _u : _u.map((c,i)=>`Column_${i}`);
            
            const cfg = Object.entries(config.config||{}).reduce<KeyValuePair<"integer"|"number"|"date"|"string">>((p,c)=>{
                switch(c[1].toLowerCase()){
                    case "integer": p[c[0]]="integer";break;
                    case "number": p[c[0]]="number";break;
                    case "date": p[c[0]]="date";break;
                    default: p[c[0]]="string";break;
                }
                return p;
            },{})
            const col = u.map<{name:string, type:"integer"|"number"|"date"|"string"}>(x=>({type:cfg[x.trim()]||"string",name: x.trim()}));
            if(DatabaseConnection.inst[name]){
                DatabaseConnection.inst[name].change(col);
            }else{
                DatabaseConnection.inst[name] = new TempDB(name,col);
            }
            this.column = col;
        }catch(ex){
            logger.error(ex);
        }
    }
    read<T extends DataSchema>(entity: TableDataDB<T>, criteria: QueryCriteria): Promise<DataResult<T>> {
        const tableName=`"${entity.schema}"."${entity.table}"`;
        return new Promise((res,rej)=>{
            const worker = new Worker(getRoot(path.resolve(__dirname,"../../.."),"drivers/database/FilesData/worker.js"), {
                workerData: { col: this.column  , stmt:["", criteria], config: this.Config, schema: entity.schema, table: entity.table, root: getRoot(__dirname,null), name: this.name },
                env:process.env
            } as any);
            worker.on("message",(data:{data:T[], count:number, column:{name:string, type:"integer"|"number"|"date"|"string"}[]})=>{
                worker.terminate().finally(()=>{
                    res({
                        data: data.data,count:data.count
                    });
                })
            });
            worker.on("error",(err)=>{
                worker.terminate().finally(()=>{
                    rej(err);
                })
            })
        });
    }
    raw_search<S extends DataSchema>(statement: string, seq: iSequence): Promise<{ data: S[]; column: { name: string; type: "string" | "number" | "boolean" | "integer" | "date"; len?: number | undefined; }[]; } | null> {
        const temp = parseStatement(statement);
        return new Promise((r,rej)=>{
            const worker = new Worker(getRoot(path.resolve(__dirname,"../../.."),"drivers/database/FilesData/worker.js"), {
                workerData: { stmt: temp, config: this.Config, name: this.name, root: getRoot(__dirname,null) }, 
                env:process.env
            } as any);
            worker.on("message",(data:{data:S[], count:number, column:{name:string, type:"integer"|"number"|"date"|"string"}[]})=>{
                worker.terminate().finally(()=>{
                    r({data:data.data,column:data.column});
                })
            });
            worker.on("error",(err)=>{
                worker.terminate().finally(()=>{
                    rej(err);
                })
            })
        });
    }
        
    insert<T extends DataSchema>(entity : TableDataDB<T>, ...data1:T[]):Promise<boolean>{ 
        return Promise.reject("Not implemented")
    }
    updateByCriteria<T extends DataSchema>(entity : TableDataDB<T>, data: Partial<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        
        return Promise.reject("not implemented")
     }
    removeByCriteria<T extends DataSchema>(entity : TableDataDB<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        
        return Promise.reject("not implementerd")
     }

   
    transact(): Promise<DbTransact> {
        return Promise.reject("not implementerd")
    }
    commit(trans: DbTransact): Promise<boolean> {
        return Promise.reject("not implementerd")
    }
    rollback(trans: DbTransact): Promise<boolean> {
        return Promise.reject("not implementerd")
    }
    _connect(): Promise<boolean> {
        return Promise.resolve(true);
    }
    _close(): Promise<void> {
        return Promise.resolve();
    }
    clone(): DbConnection {
        return new DatabaseConnection(this.name,this.driver ,this._config as ServerConfig,true)
    }
}