import { DbConnection } from "./data_connection";
import { ColumnString, ColumnDate, Broadcast, ColumnDefinition,  encrypt,   ExtError,  getClassName, getLog, SYSTEM_CONSTANT } from "@rmf/sharedlibrary"
import { GetActualType, GetColumnDef, QStr, SYSTEM_KEY, getCodeClassName, getValueToType } from "../utility";
import path from "path"
import {Worker} from "worker_threads"
import { ParameterModel } from "@rmf/sharedlibrary/source/column_type";
import { getRoot } from "../root"
const logger = getLog();


export class DataModel {
    constructor(schema:string,name: string, ...column:ParameterModel[]){
        this._columns = column;
        this._table=name;
        this._schema = schema;
    }
    protected _schema:string;
    protected _columns: ParameterModel[];
    protected _table : string 
    public get table(){ return this._table; }
    public get columns() { return this._columns; }
    public get schema() { return this._schema; }
}


export abstract class TableDataDB<T extends DataSchema> extends DataModel {
    static all_avail : TableDataDB<any>[]=[];

    private _isView: boolean
    private _driver: string
    private _Register : boolean = false;
    private _selectedCol : ColumnDefinition[] ;
    static all_instances: {[key:string]:KeyValuePair<TableDataDB<DataSchema>>} =  {};
    get TableType(){ return "TABLE"};
    static id(schema:string, table:string){
        return `${schema}\t${table}`;
    }
    get eventId() {
        return `${this.schema}:${this.table}`
    }
    get dictId() {
        return TableDataDB.id(this.schema||"",this.table);
    }
    protected constructor(driver:string, table:string, schema:string, isView:boolean, Register:boolean, columns: ColumnDefinition[]){
        super(schema,table, ...columns);
        this._driver = driver;
        this._isView = !!isView
        this._columns = columns;
        this._Register = Register;
        this._selectedCol = columns.filter(x=>x.alias);
        if(Register){
            const y = TableDataDB.all_instances[driver]||{}
            y[this.dictId] = this; 
            TableDataDB.all_instances[driver]=y;   
        }
        TableDataDB.all_avail.push(this);
    }
    updateColumn(col:ParameterModel[]){
        this._columns = col;
        this._selectedCol = this._selectedCol.filter(x=>col.find(e=>e.name===x.name));
    }
    protected get selectedColumn (){
        return this._selectedCol.length ? this._selectedCol : this.columns;
    }
    public get driver(){return this._driver;}
    public get isView(){return this._isView;}
    public get isRegister(){ return this._Register;}
    private get className() {
        return getClassName(this.table);
    }
    protected getCriteria(id: element_type[]):Partial<T>{
        return this.columns.filter(x=>x.isPK).reduce((p:Partial<T> ,c, i)=>{
            (p[c.name] as any) = id[i];
            return p;
        },{});
    }
    insert(...data:T[]){
        if(this.isView)return Promise.reject("Error");
        let conn = DbConnection.connections[this._driver].clone();
        return new Promise<boolean>((res,rej)=>{
            try{
                conn.connect().then(conn=>{
                    //const tra=await conn.transact()
                    const ins = data.map(x=>{
                        return this.columns.reduce((p:KeyValuePair<any>,c)=>{
                            p[c.name]=x[c.name] || x[c.display]
                            return p;
                        },{})
                    });
                    conn.insert(this,... ins).then(x=>{
                        conn.close().finally(()=>{
                            res(true);
                        })
                    }).catch(()=>{
                        conn.close().finally(()=>{
                            res(false);
                        })
                    })
                }).catch(()=>{
                    res(false);
                })
            }catch(err){
                conn.close().finally(()=>{
                    rej(new ExtError(500,`${err}`))
                })
            }
        });
    }
    update(...data: Partial<T>[]){
        return this.__update(false,...data);
    }
    updateAppend(...data: T[]){
        return this.__update(true,...data);
    }
    

    protected __update<U extends Partial<T>>(insert:boolean,...data: U[]){
        if(this.isView)return Promise.reject("not implemented");
        const conn = DbConnection.connections[this._driver]?.clone();
        return new Promise<T[]>((res,rej)=>{
            const keys = this._columns.filter(x=>x.isPK); 
            if(!conn)return rej(new ExtError(404,"Connection not found"))
            if(keys.length===0)return rej(new ExtError(501,"Primary key not defined in the data model"))
            if(data.length===0)return rej(new ExtError(501,"no data to update"));
            conn.connect().then(conn=>{
                const data1: U[] = data.map(x=>{
                    return this.columns.reduce((p:any,c)=>{
                        if(x[c.display]!==undefined) p[c.name]=x[c.display];
                        return p;
                    },{})   
                });
                const enc = this.columns.filter(x=>x.type==="string" && x.SubType==="password")

                Promise.all(data1.map((d:any)=>{
                    d = enc.reduce((p,c)=>{
                        //d = decrypt(new Buffer(d.toString().substring(1),"base64"),SYSTEM_KEY);
                        if(p[c.name]?.length){
                            const txt = `${p[c.name]}`;
                            if(txt.length){
                                if(txt.startsWith("\t"))return p;
                                 p[c.name] ="\t"+ encrypt(`${p[c.name]}`,SYSTEM_KEY);
                            }
                        }
                        return p;
                    },d);
                    const mk = keys.map<FilterCriteria>(x=>( {key:x.name, doc:{key:"$eq",doc:d[x.name] }} ))
                    return new Promise<T[]|string|null>(res=>{
                        conn.updateByCriteria(this,d ,mk.length===1?mk[0]:{key:"$and",doc: mk}).then((u)=>{
                            if(insert && u?.length===0){
                                this.insert(d).then(()=>{
                                    res(d);
                                }).catch(ex=>{
                                    rej(new ExtError(501,`${ex}`))
                                })
                            }else{
                                res(u)
                            }
                        }).catch(ex=>{
                            res(`${ex}`);
                        })
                    })
                })).then(ex=>{
                    const y = ex.filter(x=>typeof x==="string").join("\n");
                    if(y.length)return rej(new ExtError(501,y));
                    const y1:T[] = ex.reduce((p:T[],c)=>{
                        if(Array.isArray(c)){
                            p.push(...c);
                        }
                        return p;
                    },[]);
                    res(y1);
                }).finally(()=>{
                    conn.close().then(()=>{}).catch(()=>{
                        logger.error("...........")
                    })
                })
                
            });
        });
    }

    read(query: QueryCriteria, newColumn?:KeyValuePair<string>,system?:boolean):Promise<DataResult<T>>{
        query=query||{}
        const _conn = DbConnection.connections[this._driver].clone();
        //const conn = conn2.clone();
        const cfg = this.columns.reduce((p:KeyValuePair<string>,c)=>{
            p[c.display]=c.name;
            return p;
        },{});
        return new Promise<DataResult<any>>((res,rej)=>{
            if(!_conn)return rej("no database connection")
            _conn.connect().then(conn=>{
                if(!conn)return rej(new Error("unable to connect "+this._driver));
                conn.read(this, query).then(a=>{
                    conn.close().finally(()=>{
                        const nc = Object.entries(newColumn||{}).map(x=>`${x[0]}=${x[1]}`);
                        const worker = new Worker(getRoot(path.resolve(__dirname,".."),"worker_threads/worker.js"), {
                            workerData: { newColumn: nc, project: query.project, data: a.data, match: cfg , root: getRoot(path.resolve(__dirname,'..'),null)},
                            env:process.env
                        } as any);
                        worker.on("message",(data:any)=>{
                            a.data = data;
                            worker.terminate().finally(()=>{
                                res(a);
                            })
                        });
                        worker.on("error",(err:any)=>{
                            worker.terminate().finally(()=>{
                                rej(err);
                            })
                        })
                    });
                })
            })
        });
    }
    removeByCriteria(criter:AllFilterCriteria):Promise<T[]>{
        const _conn = DbConnection.connections[this._driver].clone();
        
        return new Promise((res,rej)=>{
            if(!_conn)return rej(new ExtError(501,"driver not found"));
            _conn.connect().then((conn)=>{
                conn.read(this,{criteria:criter}).then(data=>{
                    if(!data.count)return res([]);
                    conn.removeByCriteria(this,criter).then(()=>{
                        conn.close().finally(()=>{
                            res(data.data||[]);
                        })
                    }).catch(err=>{
                        conn.close().finally(()=>{
                        rej(new ExtError(501,`${err}`))
                        });
                    })
                }).catch(err=>{
                    rej(new ExtError(501,`${err}`))    
                })
            }).catch((err)=>{
                rej(new ExtError(501,`${err}`))
            })
        });
    }

    remove(...args: string[]){
        if(this.isView)return Promise.reject("Error");
        const ks = this.columns.filter(x=>x.isPK);
        const cr = ks.map<FilterCriteria>((e,i)=>({
            key:e.name, doc:{key:"$eq", doc: getValueToType(e.type,args[i])}
        }));    
        return this.removeByCriteria({key:"$and",doc:cr});
    }
    
    get Interface(){
        const c = getCodeClassName(this.className);
        return  `export interface i${c.substring(0,1).toUpperCase()+c.substring(1)} extends DataSchema {
    ${
        this.selectedColumn.map(c=>{
            return QStr(c.display) + ":" + GetActualType(c);
        }).join(",\n    ")
    }
}`;
    }

    get TypeScriptString (){
        const mxLen = this.columns.reduce((p,c)=>Math.max(p,c.display.length+2),0);
        const mxLen2 = this.columns.reduce((p,c)=>Math.max(p,c.name.length+2),0);
        function __(c: ParameterModel){
            const f1 = QStr(c.display).padEnd(mxLen,"  ")
            const f2 = `"${c.name}",`.padEnd(mxLen2)+"\t// [data type] = "+c.type;
            return f1+"  : "+f2;
        }

        const c = getCodeClassName(this.className); 
        

        return  `export class ${c} extends TableDataDB<i${c.substring(0,1).toUpperCase()+c.substring(1)}> {
    static instance: ${c};
   
    constructor(){
        super(${this.driver},"${this.table}","${this.schema}",${this.isView},${this._Register},[
            ${
                this.columns.map(c=>{
                    return GetColumnDef(c);
                }).join(",\n            ")
            }
        ])
        ${c}.instance = this;
    }
}`
    }
}
const SystemTable : ColumnDefinition[] = [
    new ColumnString("id", "string", 128, true),
]

const AuditRecordTable:ColumnDefinition[] = [
    new ColumnDate("CreationTime", false),
    new ColumnDate("UpdateTime", false),
    new ColumnString("CreatedBy", "string", 128,false),
    new ColumnString("UpdatedBy", "string", 128,false)
]
function mergeColumn(src: ColumnDefinition[], ...target: ColumnDefinition[][]){
    target.forEach(xy=>{
        xy.forEach(x=>{
            if(src.filter(s=>x.name===s.name).length===0) src.push(x);
        });
    })
    return src;
}

export interface AuditDataSchema extends DataSchema {
    CreationTime:Date|null,
    UpdateTime:Date|null,
    CreatedBy:string|null,
    UpdatedBy:string|null
}
export interface SystemDataSchema extends DataSchema {
    id:string
}

export abstract class SystemDataTable<T extends DataSchema & SystemDataSchema,U extends (T & AuditDataSchema)=T & AuditDataSchema> extends TableDataDB<U>{
    protected broadcast:Broadcast;
    constructor(broadcast:Broadcast, driver:string, table:string, schema:string, isView:boolean, Register:boolean, columns: ColumnDefinition[]){
        super(driver, table,schema,isView,Register,mergeColumn(columns,AuditRecordTable,SystemTable));
        this.broadcast=broadcast;
    }
    get eventId() { return this.schema+":"+this.table; }
    get TableType(){ return "SYSTEM"};
    insert(...data:T[]):Promise<boolean>{
        return new Promise((Res,j)=>{
            if(data.filter(x=>x.id.startsWith("@")).length)return j(new Error("ID cannot start with @"));
            const m =data.map<U>(x=>Object.assign(x,{CreationTime:new Date(), CreatedBy:"System",UpdatedBy:null, UpdateTime:null}) as U) ;
            super.insert(...m).then(ok=>{
                if(ok && data.length)this.broadcast(SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_EVENT,this.eventId,data.reduce((p:KeyValuePair<string>,c)=>{p[`${c.id}`]="insert";return p;},{}),new Date(),[SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE])
                Res(ok);
            }).catch(j);
        })
    }
    protected __update(insert:boolean,...data: Partial<T>[]){
        return new Promise<U[]>((res,rej)=>{
            const m =data.map<Partial<U>>(x=>Object.assign(x,{UpdatedBy:"System", UpdateTime:new Date()} as any));
            super.__update(insert,...m).then((ok : U[])=>{
                if(ok.length)this.broadcast(SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_EVENT,this.eventId,data.reduce((p:KeyValuePair<string>,c)=>{p[`${c.id}`]="update";return p;},{}),new Date(),[SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE])
                res(ok);
            }).catch(rej);
        }) 
    }
    removeByCriteria(criter:AllFilterCriteria):Promise<U[]>{
        return new Promise<U[]>((res,rej)=>{
            super.removeByCriteria(criter).then((a)=>{
                if(a.length)this.broadcast(SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_EVENT,this.eventId,a.reduce((p:KeyValuePair<string>,c)=>{p[`${c.id}`]="delete";return p;},{}),new Date(),[SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE])
                res(a);
            }).catch(rej);
        }) 
    }
}

export class CustomTable extends TableDataDB<DataSchema>{
    constructor(driver:string, table:string, schema:string, isView:boolean, register:boolean, columns: ColumnDefinition[]){
        super(driver, `${table}`,`${schema}`,isView, register, columns);
    }
}