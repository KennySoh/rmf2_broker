import { DatabaseServer, ServerConfig } from "./DatabaseServer"
import fs from "fs"


import {Worker} from "worker_threads"
import { AUTH_TYPE, getHeader } from "./utility";
import { COLUMN_CONFIG } from "./worker";
import { getRoot } from "../../../root";
import path from "path"
import { DbConnection, DbDriver, TableDataDB, parseStatement } from "@rmf/drivers";
import { iSequence, DbTransact } from "@rmf/drivers/source/database/utility";

export class DatabaseConnection extends DbConnection {
    column: {name:string, type:"integer"|"number"|"date"|"string"|"array"|"object"}[] = [];
    _config:ServerConfig;
    auth:AUTH_TYPE|null=null;
    dispose(): Promise<void> {
        return Promise.resolve();
    }
    get type(): string {
        return "RestAPI"
    }
    constructor(name:string, driver: DbDriver, config:ServerConfig,noRegister?:boolean){
        super(name,driver,config,noRegister);
        this._config=config;
    }

    initiate():Promise<KeyValuePair<number|string|boolean|null>[]|null>{
        const config = this._config
        return new Promise(res1=>{
            getHeader(config,this.auth||undefined).then(o=>{
                if(o===null)return res1(null);
                this.auth = o;
            });
        });
    }
    read<T extends DataSchema>(entity: TableDataDB<T>, criteria: QueryCriteria): Promise<DataResult<T>> {
        const cfg :  {Config: ServerConfig,mode?:"schema", Auth?: AUTH_TYPE, criteria?: QueryCriteria, Column:COLUMN_CONFIG[], root:string} = {
            Config: this._config, Auth:this.auth||undefined, criteria: criteria, Column:this.column, root: getRoot(__dirname,null)
        }
        return new Promise((res,rej)=>{
            const worker = new Worker(getRoot(path.resolve(__dirname,"../../.."),"drivers/database/RestfulApi/worker.js"), {
                workerData:cfg
                ,env:process.env
            } as any);
            worker.on("message",(data:{data: T[], count:number})=>{
                worker.terminate().finally(()=>{
                    //data: resp, count, column , error:undefined
                    res({data:data.data,count:data.count});
                })
            });
            worker.on("error",(err)=>{
                worker.terminate().finally(()=>{
                    rej(err);
                })
            })
        })
    }
    raw_search<S extends DataSchema>(statement: string, seq: iSequence): Promise<{ data: S[]; column: { name: string; type: "string" | "number" | "boolean" | "integer" | "date"; len?: number | undefined; }[]; } | null> {
        const temp = parseStatement(statement);
        return new Promise((r,rej)=>{

            const cfg :  {Config: ServerConfig,mode?:"schema", Auth?: AUTH_TYPE, criteria?: QueryCriteria, root:string, Column:COLUMN_CONFIG[]} = {
                Config: this._config, Auth:this.auth||undefined, criteria: temp[1], Column:this.column, root: getRoot(__dirname,null)
            }


            const worker = new Worker(getRoot(path.resolve(__dirname,"../../.."),"drivers/database/RestfulApi/worker.js"), {
                workerData: cfg ,env:process.env
            } as any);
            worker.on("message",(data:{data: S[], column:any[]})=>{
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
        return new Promise(Res=>{
            this.initiate().then(x=>{
                return Res(x!==null);
            })
        });
    }
    _close(): Promise<void> {
        return Promise.resolve();
    }
    clone(): DbConnection {
        return new DatabaseConnection(this.name,this.driver as DatabaseServer,this._config as ServerConfig,true)
    }
}