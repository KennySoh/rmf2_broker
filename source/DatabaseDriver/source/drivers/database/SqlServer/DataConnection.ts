import {Connection, Request } from "tedious"
import { getLog, isDictionary, sequential } from "@rmf/sharedlibrary"
import { ServerConfig } from "./definition";
import { get_param, Convert } from "./utility";
import { DbConnection, DbDriver, TableDataDB, generateStatement } from "@rmf/drivers";
import { iSequence } from "@rmf/drivers/source/database/utility";
import {DbTransact} from "@rmf/drivers"
const logger=getLog();

export class DatabaseConnection extends DbConnection {
    dispose(): Promise<void> {
        return Promise.resolve();
    }
    get type(): string {
        return "SQL Server"
    }
    clone(): DbConnection {
        return new DatabaseConnection(this.name,this.driver ,this._config,true)
    }
    _config : ServerConfig;
    raw_search<S extends DataSchema>(statement: string, seq: iSequence): Promise<{ data: S[]; column: { name: string; type: data_type; len?: number | undefined; }[]; } | null> {
        return new Promise((resolve,reject)=>{
            if(!this.connection)return reject("DB_CONNECT_ERROR - DATA_BASE_ERROR");
            try{
                var ret : DataResult<any> = {data:[], count:0}
                
                var req = new Request(
                    statement,
                    (err, count, rows)=>{
                        err && logger.error(err);
                        ret.count=count===undefined?-1:count;
                    }
                )
                get_param(req,seq,[]);
                const y : {name:string,type:data_type,len?:number}[] = [];
                req.on("error",e=>{
                    e && logger.error(e);
                })
                req.on('row', function(columns) {
                    var t:KeyValuePair<{len?:number,type:data_type}|null> = {};
                    if(y.length===0)y.push(...columns.map((c:any)=>({name:c.metadata.colName, type:Convert(`${c.metadata.type.name}`)  , len:c.metadata.dataLength||undefined })));
                    columns.forEach(function(column:any) {
                        
                        if (column.value === null) {
                            t[column.metadata.colName]=null;
                        } else {
                            const v = Buffer.isBuffer(column.value) ? "0x"+column.value.toString("hex"): column.value
                            t[column.metadata.colName]=v;
                        }
                    });
                    
                    ret.data.push(t);
                });
                req.on("requestCompleted",()=>{
                    resolve({
                        data: ret.data,
                        column: y
                    });
                })
                this.connection?.execSql(req);

            }catch(ex){
                return reject("INVALID_FORMAT, SQL parse error");
            }
        });
    }
    private get connection() {
        if(this._conn)return this._conn;
        throw new Error("not connected");
    } 
    private _conn?:Connection;
    _connect(): Promise<boolean> {
        const config =this._config;
        const conn = new Connection({
            server: config.host, authentication: {type:"default", options: {userName: config.userName, password: config.password}},
            options: {
                trustServerCertificate:true,
                database: config.database
            }
            
        });
        return new Promise(res=>{
            conn.connect((err)=>{
                err && logger.error(err,JSON.stringify(config,undefined,"  "));
                if(!err)this._conn = conn;
                res(!err);
            })
        })
    }
    _close(): Promise<void> {
        
        this.connection?.close();
        return Promise.resolve();
    }
    transact(): Promise<DbTransact> {
        return new Promise((res,rej)=>{
            this.connection.beginTransaction((err=>{
                err ? res(new DbTransact()):  rej(new Error("unable to transact"));
            }))    
        })
    }
    commit(trans: DbTransact): Promise<boolean> {
        return new Promise((res)=>{
            this.connection.commitTransaction(err=>{
                res(!err);
            })
        })
    }
    rollback(trans: DbTransact): Promise<boolean> {
        return new Promise((res)=>{
            this.connection.rollbackTransaction(err=>{
                res(!err);
            })
        })
    }
    
    constructor(name:string, driver: DbDriver, config:ServerConfig, no?:boolean){
        super(name,driver,config,no);
        this._config = config;
        
    }
    read<T extends DataSchema>(entity: TableDataDB<T>,  criteria: QueryCriteria): Promise<DataResult<T>> {
        const tableName=`[${entity.schema}].[${entity.table}]`;
        return new Promise(res=>{
            this.count(tableName,criteria).then(count=>{
                var stmt = "select "+ entity.columns.map(x=>this.callback?this.callback(x.name):x.name).join(",") + ` from ${tableName}`;
                var cr = generateStatement(criteria,this.sequence());
                if(cr.filter){
                    stmt = stmt+" where "+cr.filter;
                }
                if(cr.order) stmt = stmt + " " + cr.order;
                if(criteria.pagination){
                    const mn = Math.max(criteria.pagination.current_page,0)*criteria.pagination.page_size;
                    const mx = mn+criteria.pagination.page_size;
                    if(!cr.order){
                        stmt = stmt + " order by ["+entity.columns[0].name+"]";
                    }
                    stmt = stmt + ` offset ${mn} rows fetch next ${Math.max(mx-mn,1)} rows only`
                }
                this.raw_search<T>(stmt, cr.sequence).then(ret=>{
                    const t = entity.columns.filter(c=>c.type==="arrayModel" || c.type==="complex" || c.type==="complexModel" || c.type==="options");
                    ret?.data.forEach((x:any)=>{
                        t.forEach(c=>{
                            x[c.name] =x[c.name] ? JSON.parse(x[c.name]) : null;
                        })
                    })
                    res({data: ret?.data||[], count});
                })
            })
        })
    }
    updateByCriteria<T extends DataSchema>(entity : TableDataDB<T>, data: Partial<T>, criteria:AllFilterCriteria): Promise<T[]|null>{
        const table = this.tableName(entity.schema||"dbo", entity.table);
        var seq = this.sequence();
        const typ:data_type[] = [];
        const columns = entity.columns;
        var ks = Object.entries(data).filter(c=>columns.findIndex(C=>C.name===c[0])>=0);
        
        const vv = ks.map(k=>{
            
            const y= columns.find(c=>c.name===k[0]);
            var ke=(isDictionary(k[1]) || Array.isArray(k[1]))?k[1].toString():k[1];
            const ty = y?.type||"string"
            switch(ty){
                case "options":
                case "dropdown":
                case "complex":
                case "complexModel":
                case "arrayModel": typ.push("string"); break;
                case "file":typ.push("string");break;
                default: typ.push(ty);
            }
            return seq.process(ke===undefined?null:ke);
        })
        var cr1 = generateStatement({criteria:criteria}, seq);
        var oldData : T[] = [];
        return new Promise(res=>{

            var seq1=this.sequence();
            const cr = generateStatement({criteria: criteria}, seq1)
            var query = `select ${columns.map(c=>this.callback(c.name)).join(", ")} from ${table} where ${cr.filter}`;
            this.raw_search<T>(query,seq1).then(o=>{
                oldData.push(...(o?.data)||[]);
                var stmt = `update ${table} set ${ ks.map((c,i)=>`"${c[0]}" = ${vv[i]}`).join(", ") } where ${cr1.filter}`
                var req=new Request(stmt,(Err,da,data)=>{
                    
                })
                req.on("requestCompleted",()=>{
                    res(oldData);
                });
                get_param(req,seq,typ);
                this.connection?.execSql(req)
            })
            
        })
    }
    
    insert<T extends DataSchema>(entity : TableDataDB<T>, ...data1:T[]):Promise<boolean>{ 
        const columns = entity.columns;
        const y= sequential(...data1.map(data=>()=>new Promise((res,rej)=>{
            var ks = Object.entries(data).filter(c=>columns.findIndex(d=>d.name===c[0])>=0)
            
            var se=this.sequence();
            const typ:data_type[]=[];
            const pp = ks.map(k=>{
                let m=k[1];
                if(m===undefined || m===null)return se.process(null);;
                const y= columns.find(c=>c.name===k[0]);
                const ty = y?.type||"string"
                switch(ty){
                    case "options":
                    case "dropdown":
                    case "complex":
                    case "complexModel":
                    case "arrayModel":
                        m=JSON.stringify(m);
                        typ.push("string"); break;
                    case "file":typ.push("string");break;
                    default: typ.push(ty);
                }
            
                if(m===null){
                    return se.process(null);
                }        
                if((typeof m==="object"  && !(m instanceof Date))|| Array.isArray(m)){
                    return se.process(m.toString())
                }else{
                    return se.process(m);
                }
            })
            
            
            const sql = `INSERT INTO ${this.tableName(entity.schema||"", entity.table)} (${ks.map(c=>this.callback(c[0])).join(", ")}) VALUES(${pp.filter(c=>!!c).join(",")})`;
            var req = new Request(sql,(err, count, data)=>{
                if(err){
                    logger.error(err);
                    rej(err);
                }
            })
            
            var ret: DataResult<any> ;
            
            req.on("requestCompleted",()=>{
                res(true);
            })
            req.on("error",(e)=>{
                logger.error(e);
                rej(e);
            })
            get_param(req,se,typ);
            this.connection?.execSql(req)
            
        })));
        return new Promise<boolean>((x,e)=>{
            y.then(()=>{
                x(true);
            }).catch(ex=>{
                e(ex)
            })
        })
        
        
        
    }
    removeByCriteria<T extends DataSchema>(entity : TableDataDB<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        
        const table = this.tableName(entity.schema||"dbo", entity.table);
        
        var stmt = `from ${table}`;
        var cr = generateStatement({criteria:criteria},this.sequence(),this.callback);
        if(cr.filter){
            stmt = stmt+" where "+cr.filter;
        }
        const columns = entity.columns;
        return new Promise(res=>{
            this.raw_search<T>(`select ${columns.map(c=>`"${c.name}"`).join(", ")} ${stmt}`,cr.sequence).then(o=>{
                var del = `delete from ${table} where ${cr.filter||"1=1"}`;
                var req = new Request(del,(err,rw,data)=>{

                })
                get_param(req,cr.sequence,[]);
                
                req.on("requestCompleted",()=>{
                    res((o?.data||[]));
                })
                req.on("error",(r)=>{
                    r && logger.error(r);
                    res(null);
                })
                this.connection?.execSql(req);
            })
        });
    }
}
