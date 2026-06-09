import { Filter, FindCursor, Binary, MongoClient, Db, MongoClientOptions, Collection, FindOptions } from "mongodb";
import { ColumnDefinition, SIMPLE_ELEMENT, getLog, sequential } from "@rmf/sharedlibrary";
import { ServerConfig } from "./DatabaseServer";
import path from "path"
import { DbConnection, TableDataDB, DbDriver, ParamSequence, parseStatement } from "@rmf/drivers";

type EntitySettings = KeyValuePair<any>

const logger = getLog()

function preg_quote (str : string, delimiter : string | null = null):string {
    return (str + '').replace(new RegExp('[.\\\\+*?\\[\\^\\]$(){}=!<>|:\\' + (delimiter || '') + '-]', 'g'), '\\$&');
}
function globStringToRegex(str : string) : RegExp {
    return new RegExp(preg_quote(str).replace(/\\\*/g, '.*').replace(/\\\?/g, '.'), 'g');
}
function search<S extends EntitySettings>(name: string, columns: ColumnDefinition[], criteria: FilterCriteria | GroupFilterCriteria | null | undefined) : Filter<S> | undefined {
    if(!criteria)return undefined;
    if(Array.isArray(criteria.doc)){
        const fss = criteria.doc.map(crs=>search(name, columns, crs)).reduce((p:EntitySettings[],c)=>{
            if(c)p.push(c);return p;
        },[]);
        var a : Filter<EntitySettings>= fss.length==1?fss[0]:{};
        if(fss.length>1){
            a[criteria.key] = fss;
        }
        return a as Filter<S>;
    }
    var sa :Filter<EntitySettings|KeyValuePair<RegExp>> = {};
    var op : {[key:string] : element_type  | RegExp } ={}
    if(criteria.doc.key=="$like"){
        sa[criteria.key] = globStringToRegex((criteria.doc.doc||"").toString()) 
        return sa as Filter<S>;
    }else{
        op[criteria.doc.key] =  criteria.doc.doc;
    }
    sa[criteria.key] = op
    return sa as Filter<S>;
}
function callback<S extends EntitySettings>(cursor: FindCursor<S>, order: {field:string, ascending:boolean}|undefined, pagination:{current_page:number, page_size:number}|undefined, count: number=-1 ): Promise<DataResult<S>>{
    if(order){
        var t = `{"${order.field}":${order.ascending?1:-1}}`
        var o = JSON.parse(t);
        cursor = cursor.sort(o);
    }
    if(pagination){
        const start = (pagination.current_page) * pagination.page_size;
        cursor = cursor.skip(Math.max(start,0)).limit(Math.max(1,pagination.page_size));
    }

    return new Promise<DataResult<S>>(resolve=>{
        cursor.toArray().then(val=>{
            val.forEach(c=>{
                Object.entries(c).forEach(x=>{
                    if(x[1] instanceof Binary){
                        (c as any)[x[0]] = x[1].buffer.toString();
                    }
                })
            })
            resolve({
                data: val,
                count:count < 0?val.length : count
            });
        });
    })
}
function internal<S extends EntitySettings>(criteria : GroupFilterCriteria | FilterCriteria): Filter<S>  {
    if(Array.isArray(criteria.doc)){

        var temp = criteria.doc.map(l=>{return internal(l)});
        var t : Filter<EntitySettings> = {}
        t[criteria.key] = temp;
        return t as Filter<S>
    }else{
        var bs :Filter<EntitySettings> = {};
        var op : Filter<EntitySettings> = {};

        op[criteria.doc.key] = criteria.doc.doc;
        bs[criteria.key] = op;
        return bs as Filter<S>;
    }
    return {};
}
function emptyString(s:string|null|undefined){
    if(s===null || s===undefined || s.length===0)return true;
    return false;
}


export class DatabaseConnection extends DbConnection{
    get type(): string {
        return "mongodb"
    }
    clone(): DbConnection {
        return new DatabaseConnection(this.name,this.driver,this._config as ServerConfig,true)
    }
    read<T extends DataSchema>(entity: TableDataDB<T>, criteria: QueryCriteria): Promise<DataResult<T>> {
        
        return new Promise((res,rej)=>{
            //const tableName=`"${entity.schema}"."${entity.table}"`;
            const collection = this.database?.collection(entity.table);
            if(!collection)return rej();
            const _criteria = (criteria?search(entity.table, entity.columns as ColumnDefinition[], criteria.criteria):{})||{};
            const cursor = collection.find<T>(_criteria);
            if(criteria && criteria.pagination){
                this.count(entity.table,criteria).then(count=>{
                    return callback<T>(cursor,criteria.order||undefined,criteria.pagination||undefined,count).then(data=>{
                        res(data);
                    }).catch(err=>{
                        logger.error(err);
                        rej("ERROR");
                    })
                })
            }else{
                return callback<T>(cursor,criteria?.order||undefined,criteria?.pagination||undefined,-1).then(data=>{
                    res(data);
              }).catch(err=>{
                  logger.error(err);
                  rej(err);
              })
            }
        })
    }
    dispose(): Promise<void> {
        return this.close();
    }
    //#region internal
    private client !: MongoClient;
    private database?: Db;
    

    constructor(name:string, driver: DbDriver, config:ServerConfig,noRegister?:boolean){
        super(name,driver,config,noRegister);
        const user = config["authuser"]||undefined, pwd = config["authpassword"]||undefined;
        const P = path.join("database",name);
        const options : MongoClientOptions = {
            auth:user?.length && pwd?.length?{  username:user,  password:pwd    }:undefined,
            authMechanism:config.authMechanism?.length?config.authMechanism:undefined,
            tls: emptyString(config.TLSCAFile)?undefined:true,
            tlsAllowInvalidCertificates:true,
            tlsAllowInvalidHostnames:config.allowInvalidHost,
            tlsCAFile:emptyString(config.TLSCAFile)?undefined:path.join(P,"TLSCAFile.orig"),
            tlsCertificateKeyFile:emptyString(config.tlsCertificateKeyFile)?undefined:path.join(P,"tlsCertificateKeyFile.orig"),
            tlsCertificateKeyFilePassword : emptyString(config.tlsCertificateKeyFile)?undefined: (config.tlsCertificateKeyFilePassword || undefined),
            authSource:config.authSource?.length?config.authSource:undefined,
            connectTimeoutMS:5000,
            serverSelectionTimeoutMS:5000,
        }
        try{
            const url = (config.protocol?.length?"mongodb+srv://":"mongodb://")+config.host+":"+(config.port||27017)
            this.client = new MongoClient(url, options);
        }catch(ex){
            logger.error(ex);
        }
    }
    tables(){
        return new Promise<string[]>(res=>{
           
            this.database?.collections().then(cols=>{
                res(cols.map(c=>
                    c.collectionName
                ))
            })
        
        })
    }
    schema (schema:string, table: string) :Promise<{pks:string[], columns?:
        {name:string,type: "object"|"arraystr"|"arrayobj"| typeof SIMPLE_ELEMENT[number]}[] }>{
        return new Promise(res=>{
            this.__query(table,[],{pagination:{current_page:0, page_size:100}}).then(ret=>{
                if(ret===null || ret.count<=0)return res({pks:["_id"], columns:[]});
                const  o = ret.data.reduce((p:KeyValuePair<["object"|"arraystr"|"arrayobj"| typeof SIMPLE_ELEMENT[number] ,number]>,c)=>{
                    return Object.entries(c).reduce((p,c)=>{
                        if(p[c[0]])return p;
                        if(c[1]===null || c[1]===undefined)return p;
                        if(Array.isArray(c[1])){
                            if(c[1][0]===undefined){ p[c[0]]=["arrayobj",0]; return p;}
                            if(typeof c[1][0]==="object"){ p[c[0]]=["arrayobj",0]; return p;}
                            p[c[0]]=["arraystr",0];
                            return p;
                        }
                        var ct=typeof c[1];
                        
                        if(c[1] instanceof Date){p[c[0]]=["date",0];return p;}  
                        if(c[1] instanceof Binary){
                            p[c[0]]=["string",0]
                            return p;
                        } 
                        if(ct==="function" || ct==="symbol" || ct==="undefined"){
                            return p;
                        }
                        if(ct==="object"){p[c[0]]=["object",0];return p;}
                        var t:"string" | "number" | "boolean" | "date"  | "integer"=ct==="bigint"?"integer":ct;
                        if(t==="number" && Number.isInteger(c[1]))t="integer";
                        p[c[0]]=[t,Math.max(t==="string"?`${c[1]}`.length:0,p[c[0]]?.[1]||0)];
                        return p;
                    },p);
                },{});
                res({
                    columns:Object.entries(o).map(c=>({name:c[0],type:c[1]?.[0]||"string", len:c[1]?.[1] })),
                    pks:["_id"]
                })
            }).catch(ex=>{
                logger.error(ex);
                res({
                    columns:[],pks:[]
                })
            });
        });
    }

    _connect() : Promise<boolean>{
        const config:ServerConfig = this.Config as ServerConfig;
        return new Promise<boolean>((resolve,reject)=>{
            if(this.client==null)return reject("Unable to connect MongoDB");
            this.client.connect().then(()=>{
                this.database = this.client?.db( Array.isArray(config.database)?config.database[0]:config.database);
                resolve(true);
            }).catch(err=>{
                logger.error(err);
                resolve(false);
            });
        });
    }
    _close():Promise<void>{
        return this.client.close(true);
    }
    count(table: string, criteria?: QueryCriteria | undefined, col?:Collection<any>): Promise<number> {
        return new Promise(res=>{
            if(!this.database)return res(-1);
            const collection = col &&  this.database.collection(table);
            if(!collection)return res(-1);
            const _criteria = (criteria?search(table, [], criteria.criteria):{})||{};
            collection.countDocuments(_criteria).then(v=>{
                res(v);
            })
        })
    }
    protected __query<S extends EntitySettings>(table:string, columns: ColumnDefinition[], criteria: QueryCriteria | undefined):Promise<DataResult<S>|null>{
        if(!this.database)return Promise.resolve(null);
        const collection = this.database.collection(table);
        const _criteria = (criteria?search(table, columns, criteria.criteria):{})||{};
        const cursor = collection.find<S>(_criteria);
        return new Promise((resolve,reject)=>{
            if(criteria && criteria.pagination){
                this.count(table,criteria,collection).then(count=>{
                    return callback<S>(cursor, criteria.order||undefined,criteria.pagination || undefined, count).then(data=>{
                        resolve(data);
                    }).catch(err=>{
                        logger.error(err);
                        reject(err);
                    })
                }).catch((err)=>{
                    logger.error(err);
                    reject(err);
                })
            }else{
                return callback<S>(cursor,criteria?.order||undefined,criteria?.pagination||undefined,-1).then(data=>{
                      resolve(data);
                }).catch(err=>{
                    logger.error(err);
                    reject(err);
                })
            }
        });
    }
    insert<T extends DataSchema>(entity : TableDataDB<T>, ...data1:T[]):Promise<boolean>{ 
        if(!this.database)return Promise.resolve(false);
        const collection = this.database.collection(entity.table);
        data1.forEach((x:any)=>{
            x._id = entity.columns.filter(x=>x.isPK).map(k=>{
                return x[k.name]
            }).join("\t");
        })
        return new Promise<boolean>((resolve)=>{
            collection.insertMany(data1).then(()=>{
                resolve(true);
            }).catch((ex)=>{
                logger.error(ex);
                resolve(false);
            })
        });
    }
    updateByCriteria<T extends DataSchema>(entity : TableDataDB<T>, data: Partial<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        return new Promise(res=>{
            this.__update(entity.table,entity.columns as ColumnDefinition[], data, criteria).then(x=>{
                res(x as T[]);
            })
        })        
     }
    removeByCriteria<T extends DataSchema>(entity : TableDataDB<T>, criteria:AllFilterCriteria):Promise<T[]|null> { 
        return new Promise(res=>{
            this.reemove(entity.table,entity.columns as ColumnDefinition[],criteria).then(x=>{
                res(x as T[]);
            })
        })    
    }
    

    protected __update<S extends EntitySettings>(table:string, columns: ColumnDefinition[],  data: Partial<EntitySettings>, keys:   FilterCriteria | GroupFilterCriteria | element_type[]): Promise<S[]|null>{
        if(!this.database)return Promise.resolve(null);
        const collection = this.database.collection(table);
        const cr = search(table, columns,Array.isArray(keys)?this.find_by_id(columns,keys):keys);

        if(cr===undefined)return Promise.resolve(null);
        const red = columns.reduce((p: EntitySettings,c)=>{
            if(data[c.name]!==undefined){
                p[c.name] = data[c.name] ;
            }
            return p;
        },{} ) as S
        delete red._id;
        return new Promise(resolve=>{
            collection.updateMany(cr,{"$set":red}).then((ret)=>{
                resolve([red]);
            }).catch(ex=>{
                resolve(null);
            });
        });
    }
    protected reemove<S extends EntitySettings>(table:string, columns: ColumnDefinition[],  criteria:  element_type[]| FilterCriteria | GroupFilterCriteria|"flushed"):Promise<S[]|null>{
        if(!this.database)return Promise.resolve(null);
        const collection = this.database.collection(table);
        if(criteria==='flushed'){
            return new Promise(r=>{
                collection.deleteMany({}).finally(()=>r([]));
            });
        }
        var CR  = search(table, columns, Array.isArray(criteria)?this.find_by_id(columns, criteria):criteria);
        if(CR===undefined)return Promise.resolve(null);
        var TCR = CR;
        return new Promise(resolve=>{
            callback<S>(collection.find<S>(TCR),undefined, undefined, -1).then(ret=>{
                collection.deleteMany(TCR).then(()=>{
                    resolve(ret.data);
                }).catch(()=>{
                    resolve([]);
                })
                
            });
        });
    }
    create<S extends EntitySettings>(table: string, columns:ColumnDefinition[],isContinue:boolean):Promise<boolean>{
        if(!this.database)return Promise.reject("database collection not found");
        if(isContinue)return Promise.resolve(false);
        var db = this.database;
        return new Promise((resolve,reject)=>{
           db.listCollections({name:table}).toArray().then(c=>{
               if(c.length>0){
                   return reject("INSTANCE ALREADY_EXIST-DATA_BASE_ERROR-unable to create new table");
               }
               resolve(true);
           })
        });
    }
    raw_search<S extends EntitySettings>(statement: string,seq : ParamSequence):Promise<{data:S[],column:
        ({name:string,type:data_type|"object",len?:number}|
            {name:string,type:"array",subtype:string,len?:number})[]
        }|null>{
        return new Promise((resolve,reject)=>{
            if(!this.client || !this.database)return reject("DB_CONNECT_ERROR - DATA_BASE_ERROR");
            var database: Db = this.database;
            if(!this.database)return Promise.resolve(null);
            try{
                var config : [string, QueryCriteria,null|{name:string,id:string}[]] = parseStatement(statement);
                var filter : Filter<S>  = {};
                if(config[1].criteria){
                    filter = internal<S>(config[1].criteria);
                }
                var opt : FindOptions<S extends S ? S: S> = {limit:undefined, sort: undefined};
                if(config[1].order){
                    opt.sort = [[config[1].order.field, config[1].order.ascending ? 1:-1]]
                }
                if(config[1].pagination){
                    opt.limit = config[1].pagination.page_size;
                }
                database.collection<S>(config[0]).find<S>(filter , opt).toArray().then(data=>{
                    const x =[... data.slice(0,5), ...data.slice(-5)];
                    const cols = x.reduce((p:KeyValuePair<data_type|"object"|"arrayobj"|"arraystr">,c:EntitySettings)=>{
                        return Object.entries(c).reduce((a,b)=>{
                            if(b[1]===null || b[1]===undefined)return a;
                            if(Array.isArray(b[1])){ 
                                if(b[1][0])
                                switch(typeof b[1][0]){
                                    case "string":a[b[0]]="arraystr";return a;
                                    case "object":a[b[0]]="arrayobj";return a;
                                    default:throw new Error("rmf_db only support string or object in array");
                                }
                            }
                            if(b[1] instanceof Date) { a[b[0]]="date";return a;}
                            switch(typeof b[1]){
                                case "bigint": {a[b[0]]="integer";return a;}
                                case "object":{ a[b[0]]="object"; return a; }
                                case "function":
                                case "symbol":{ a[b[0]]="string"; return a;};
                                case "boolean":{ a[b[0]]="boolean"; return a;};
                                case "number":{  a[b[0]]="number"; return a;};
                                case "string":{  a[b[0]]="string"; return a;};
                            }              

                            return a;
                        },p)
                    },{})

                    if(config[2]?.length){
                        const c=config[2];
                        data = (data||[]).map(x=>{
                            return c.reduce((p:any,c)=>{
                                p[c.name||c.id] = x[c.id]
                                return p;
                            },{})
                        })
                    }
                    
                    resolve({
                        data:data||[], column:Object.entries(cols).map(x=>{
                            const y=x[1];
                            switch(y){
                                case "arrayobj":return {name:x[0],type:"array",subtype:"object"};
                                case "arraystr":return {name:x[0],type:"array",subtype:"string"}
                                default:return {name:x[0], type:y}
                            }
                        } )
                    });
                }).catch((err)=>{
                    reject("Invalid SQL\n"+err);
                });
            }catch(ex){
                return reject(("INVALID_FORMAT, SQL parse error\n"+ex+"\n"+statement));
            }
        });
    }


}
