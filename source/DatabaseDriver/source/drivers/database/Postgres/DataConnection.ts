import { COMPARE_OPERATOR, getLog, isDictionary, isGroupFilter, sequential } from "@rmf/sharedlibrary"
import { DatabaseDriver } from "./DatabaseServer"
import {Client, types} from "pg"
import { ServerConfig } from "./definition";
import { convert } from "./utility";
import { NumberSequence, DbConnection, TableDataDB } from "@rmf/drivers";
import { iSequence } from "@rmf/drivers/source/database/utility";
import { DbTransact } from "@rmf/drivers";
const logger = getLog();

types.setTypeParser(1700,parseFloat);
types.setTypeParser(1042,(s)=>s.trimEnd())

function get_filter(c:FilterCriteria|GroupFilterCriteria, seq:iSequence):{filter:string, seq:iSequence}{
    if(isGroupFilter(c)){
        var te = c.doc;
        var qr = "";
        var o = te.map(v=>{
            return get_filter(v,seq);
        })
        return {
            filter: o.map(x=>x.filter).join(` ${c.key==="$and"?"and":"or"} `),
            seq:seq
        }
    }else{
        var x = COMPARE_OPERATOR.filter(op=>op[0]==c?.doc?.key)
        return {
            filter:`("${c.key}" ${x[0][1]} ${seq.process(c.doc.doc)})`,
            seq: seq
        }
    }
}
function generateStatement(criteria: QueryCriteria,_seq?:iSequence):{order?:string, filter?:string, sequence:iSequence}{
    var seq=_seq||new NumberSequence();
    var filter = criteria.criteria?.key?get_filter(criteria.criteria,seq):undefined;
    var ordder = criteria.order?` order by "${criteria.order.field}" ${criteria.order.ascending?"asc":"desc"}`:undefined
    return { filter:filter?.filter, order:ordder, sequence:seq};
}


export class DatabaseConnection extends DbConnection {
    dispose(): Promise<void> {
        return Promise.resolve();
    }
    get type(): string {
        return "Postgres"
    }
    client!: Client;
    _config: ServerConfig;
    constructor(name:string, driver: DatabaseDriver, config:ServerConfig,noRegister?:boolean){
        super(name,driver,config,noRegister);
        this._config = config;
    }
    read<T extends DataSchema>(entity: TableDataDB<T>, criteria: QueryCriteria): Promise<DataResult<T>> {
        const tableName=`"${entity.schema}"."${entity.table}"`;
        return new Promise(res=>{
            this.count(tableName,criteria).then(count=>{
                var stmt = "select "+ entity.columns.map(x=>this.callback?this.callback(x.name):x.name).join(",") + ` from ${tableName}`;
                const seq = this.sequence();
                var cr = generateStatement(criteria,seq);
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
                            x[c.name] =x[c.name] ? (typeof x[c.name]==="string"? JSON.parse(x[c.name]):x[c.name]) : null;
                        })
                    })

                    res({data: ret?.data||[], count});
                })
            })
        })
    }
    raw_search<S extends DataSchema>(statement: string, seq: iSequence): Promise<{ data: S[]; column: { name: string; type: "object"|"string" | "number" | "boolean" | "integer" | "date"; len?: number | undefined; }[]; } | null> {
        return new Promise((resolve,reject)=>{
            if(!this.client)return reject("DB_CONNECT_ERROR - DATA_BASE_ERROR");
            try{
                this.client.query(statement, seq.parameters.map(c=>c.value as any),(err, x)=>{
                    if(err)return reject(err);
                    try{
                        const y = (x.fields||[]).map(k=>{
                            const tt=convert(k.dataTypeID);
                            return {
                                name:k.name, type:tt, typeId:k.dataTypeID,
                                len:tt==="string"?Math.max(128,...x.rows.map(e=>`${e[k.name]}`.length)):undefined
                            }
                        });
                        resolve({
                            data: x.rows ,column:y
                        });
                    }catch(ex){
                        reject(ex);
                    }
                });
            }catch(ex){
                return reject("INVALID_FORMAT, SQL parse error");
            }
        });
    }
        
    insert<T extends DataSchema>(entity : TableDataDB<T>, ...data1:T[]):Promise<boolean>{ 
        const columns = entity.columns;
        const y= sequential(...data1.map(data=>()=>new Promise<void>((res,rej)=>{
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
                    case "complex":  //m=JSON.stringify(m); typ.push("string"); break;
                    case "complexModel":
                    case "arrayModel": //typ.push("string"); m = m===null ? m : JSON.stringify(m); break;
                        typ.push("object");break;
                    case "file":typ.push("string");break;
                    default: typ.push(ty);
                }
            
                if(m===null){
                    return se.process(null);
                }        
                return se.process(m);
                
            })
            const sql = `INSERT INTO ${this.tableName(entity.schema||"", entity.table)} (${ks.map(c=>this.callback(c[0])).join(", ")}) VALUES(${pp.filter(c=>!!c).join(",")})`;
            
            this.client.query(sql,se.parameters.map(x=>x.value as any)).then((e)=>{
                res();  
            })
            
        })));
        return new Promise<boolean>((x,e)=>{
            y.then(()=>{
                x(true);
            }).catch(ex=>{
                e(ex)
            })
        })
    }
    updateByCriteria<T extends DataSchema>(entity : TableDataDB<T>, data: Partial<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        const table = this.tableName(entity.schema||"dbo", entity.table);
        var seq = this.sequence();
        const typ:data_type[] = [];
        const columns = entity.columns;
        var ks = Object.entries(data).filter(c=>columns.findIndex(C=>C.name===c[0])>=0);
        
        const vv = ks.map(k=>{
            
            const y= columns.find(c=>c.name===k[0]);
            var ke=k[1];// (isDictionary(k[1]) || Array.isArray(k[1]))?JSON.stringify(k[1]):k[1];
            const ty = y?.type||"string"
            switch(ty){
                case "options":
                case "dropdown":
                case "complex":
                case "complexModel":
                case "arrayModel":

                     typ.push("object"); break;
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
                this.raw_search(stmt,cr1.sequence).then(a=>{
                    res(o?.data||[]);
                })
            })
            
        })
     }
    removeByCriteria<T extends DataSchema>(entity : TableDataDB<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        const table = this.tableName(entity.schema||"dbo", entity.table);
        var stmt = `from ${table}`;
        var cr = generateStatement({criteria:criteria},this.sequence());
        if(cr.filter){
            stmt = stmt+" where "+cr.filter;
        }
        const columns = entity.columns;
        return new Promise(res=>{
            this.raw_search<T>(`select ${columns.map(c=>`"${c.name}"`).join(", ")} ${stmt}`,cr.sequence).then(o=>{
                const sql = `delete from ${table} where ${cr.filter||"1=1"}`;
                this.client.query(sql,cr.sequence.parameters.map(x=>x.value as any)).then((e)=>{
                    e && logger.error(e);
                    res(o?.data||null);  
                })
                
            })
        });
     }

   
    transact(): Promise<DbTransact> {
        throw new Error("Method not implemented.");
    }
    commit(trans: DbTransact): Promise<boolean> {
        throw new Error("Method not implemented.");
    }
    rollback(trans: DbTransact): Promise<boolean> {
        throw new Error("Method not implemented.");
    }
    _connect(): Promise<boolean> {
        var t=false;
        return new Promise(res=>{
            try{
                const config = this._config;
                this.client=new Client({
                    host:config.host,
                    user:config.userName||"postgres",
                    password:config.password,
                    database:config.database,
                    port:config.port||5432
                })
                this.client.on("error",(ex)=>{
                    logger.error("ERROR POSTGRES CAUGHT")
                })
                this.client.connect(err=>{
                    err && logger.error(err);
                    res(!err)
                });
            }catch(ex){
                logger.error(ex);
                if(!t)res(false);t=true;
            }
        });
    }
    _close(): Promise<void> {
        
        return new Promise(Res=>{
            try{
                
                this.client.end(()=>{

                    Res();
                });
            }catch(ex){
                logger.error(ex);
                Res();
            }
        });
    }
    clone(): DbConnection {
        const x= new DatabaseConnection(this.name,this.driver as DatabaseDriver,this._config, true)
        return x;
    }
}