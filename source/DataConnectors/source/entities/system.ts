import { getLog, Broadcast, ColumnString, ColumnOptions, ColumnInteger, ColumnComplex, ColumnDate, all_status, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { DbConnection, filterArray, GetDataById, SystemDataTable, TableDataDB } from "@rmf/drivers"

import { AuditDataSchema } from "@rmf/drivers/source/database/data_table";
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";

const logger=getLog();

const schema = SYSTEM_CONSTANT.DB_SCHEMA
const driver = SYSTEM_CONSTANT.SYSTEM_DB_NAME



export interface iProxyRequest extends DataSchema {
    id:string
    query: string//{mode:"", type:"string",required:true, name: ""},
    pipeline:string
    interval:number|null,
    context:string[],
    servicePath:string
}

export class ProxyRequest extends SystemDataTable<iProxyRequest>{
    static instance: ProxyRequest;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"ProxyRequest",schema,false,false,[
            new ColumnString("id",undefined,128,true),
            new ColumnString("query",undefined,260,false,{description:"ID from the query created",meta:"query"}),
            new ColumnString("pipeline",undefined,260,false),
            new ColumnString("servicePath",undefined,512,false),
            new ColumnOptions("context",[]),
            new ColumnInteger("interval",undefined,{description:"update frequency by seconds"})
        ])
        ProxyRequest.instance = this;
    }
}



export interface iDatabaseConnection extends DataSchema {
    id:string,
    description:string,
    type:string,
    config:DatabaseConfig,
    active:integer
}


export interface iSavedQuery extends DataSchema {
    id:string,
    desc:string
    query:JSONObject,
    CreationTime:Date,
    UpdateTime:Date,
    CreatedBy:string,
    UpdatedBy:string
}


export class SavedQuery extends SystemDataTable<iSavedQuery> {
    static instance: SavedQuery;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"data_saved_query",schema,false,false,[
            new ColumnString("id", "string", 128,true),
            new ColumnComplex("query",[], undefined,{required:true}),
            new ColumnString("desc","multiline"),
            
            new ColumnDate("CreationTime", false),
            new ColumnDate("UpdateTime", false),
            new ColumnString("CreatedBy", "string", 128,false),
            new ColumnString("UpdatedBy", "string", 128,false)
        ])
        SavedQuery.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string>, system?:boolean): Promise<DataResult<iSavedQuery>> {
        if(system){
            return GetDataById(query,"query", this,(id:string,data:any)=>{
                return {
                    id, query: data, desc:"#System Query ", CreatedBy:"-", UpdatedBy:"-", CreationTime:new Date(), UpdateTime:new Date()
                }
            },newColumn);
        }
        return super.read(query,newColumn);
            
    }
    getById(query:string){
        return new Promise<iSavedQuery>((res, rej)=>{
            this.read({criteria:{key:"id",doc:{key:"$eq",doc:query }}}).then(r=>{
                if(r.data[0]){ return  res(r.data[0])};
                rej("record not found")
            }).catch(()=>{
                rej("error");
            })
        })
        
    }
}



export class DatabaseConnection<U extends (iDatabaseConnection & AuditDataSchema)=iDatabaseConnection & AuditDataSchema> extends SystemDataTable<iDatabaseConnection,U> {
    static instance: DatabaseConnection<iDatabaseConnection & AuditDataSchema>;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"DatabaseConnection",schema,false,false,[
            new ColumnString("id", "string", 128,true),
            new ColumnString("description", "multiline", undefined,false),
            new ColumnString("type", "string", 128,false),
            new ColumnComplex("config",[new ColumnString("host")],undefined,{required:true}),
            new ColumnInteger("active",false)
        ])
        DatabaseConnection.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string>): Promise<DataResult<U>>  {
        return new Promise(res=>{
            super.read({},newColumn).then(a=>{
                const dr=DbConnection.connections["@SYSTEM@"];
                a.data.push({id:"@SYSTEM@",description:"System generated",type:dr.driver.name(),config:dr.Config as any||{host:""},active:1,CreationTime:new Date(), UpdateTime:new Date(),CreatedBy:"", UpdatedBy:""} as U);
                let arr =  filterArray<U>(a.data,query.criteria);
                const count = arr.length;
                if(query.order){
                    const f=query.order.field as any;
                    arr.sort((a:KeyValuePair<any>,b:KeyValuePair<any>)=>{
                        
                        if(a[f]===null){
                            return 1;
                        }else {
                            if(b[f]===null){
                                return 1;
                            }else{
                                return a[f] as any > b[f] as any ?1:-1
                            }
                        }
                    });
                }
                if(query.pagination){
                    const start=query.pagination.current_page * query.pagination.page_size;
                    const end = query.pagination.page_size+start;
                    arr=arr.slice(start,end);
                }
                a.data=arr;
                a.count = count;
                res(a);
            })
        });
    }
    insert(...data: iDatabaseConnection[]): Promise<boolean> {
        data = data.filter(x=>x.id!=="@SYSTEM@");
        return super.insert(...data);
    }
}



export interface iDatabaseStatus extends DataSchema {
    id:string
    description:string
    status: all_status
    update: Date
}
export class DatabaseStatus extends TableDataDB<iDatabaseStatus> {
    static instance: DatabaseStatus;
    static status:KeyValuePair<[number,all_status]>={};
    broadcast:Broadcast;
    constructor(broadcast:Broadcast){
        super(`${driver}`,"@status",schema,true,false,[
            new ColumnString("id", "string", 128,true),
            new ColumnString("description", "multiline", undefined,false),
            new ColumnString("status", "string", 128),
            new ColumnDate("update")
        ])
        this.broadcast=broadcast;
        DatabaseStatus.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string> | undefined): Promise<DataResult<iDatabaseStatus>> {
        return new Promise((res,rej)=>{
            (DatabaseConnection.instance||new DatabaseConnection(this.broadcast)).read(query).then(data=>{
                (data.data?.length ? Promise.all(data.data.map(s=>new Promise<[string,all_status]>(res=>{
                    const e = DbConnection.connections[s.id];
                    if(!e)return res([s.id,"deleted"]);
                    if(s.id==="@SYSTEM@")return res([s.id,"connected"]);
                    const cur = DatabaseStatus.status[s.id];
                    const time=new Date().getTime();
                    if(cur && cur[0] > time ){
                        return res([s.id,cur[1]]);
                    }
                    e.connect().then(ok=>{
                        DatabaseStatus.status[s.id] = [time+60000,ok?"connected":"error"];
                        ok.close().finally(()=>{
                            res([s.id,ok?"connected":"error"])
                        })
                    }).catch((ex)=>{
                        logger.error(ex);
                        DatabaseStatus.status[s.id] = [time+60000,"error"];
                        res([s.id,"error"]);
                    })
                }))):Promise.resolve([])).then(x=>{
                    const d = data.data.map<iDatabaseStatus>((e,i)=>{
                        return {id:e.id, description:e.description, status:x[i][1],update:new Date()}
                    });
                    
                    res({data:d,count:x.length});
                })
            }).catch(ex=>{
                logger.error(ex);
                rej()
            });
        })
    }
}



