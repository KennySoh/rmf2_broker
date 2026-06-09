import { BODY_TYPE,  ComplexObject, FILE_TYPE, FromObject,  ProtectResponse, Protection,
      QueryParameter,
      SYSTEM_CONSTANT, SimpleObject, WebController, WebEndPoint,  body, encrypt, endPoint,  getLog, isElement,  param,  response,  standard_sync } from "@rmf/sharedlibrary";
import express from "express"
import fs from "fs"
import { randomUUID } from "crypto";
import  { DatabaseConnection, DatabaseStatus, iDatabaseConnection, iProxyRequest, iSavedQuery, ProxyRequest, SavedQuery } from "../entities/system";
import { DbConnection, DbDriver, tableCurdRoute } from "@rmf/drivers";
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";
import { QueryData } from "../query/query";
import { MemoryCache, sending } from "@rmf/webAppModule";
import { QueryFunctions } from "../query/queryfn";

type CONFIG_TYPE = KeyValuePair<element_type[]|element_type|null|CONFIG_TYPE>

type DATABASE_CONFIG<T> = { id: string, config: T};

//connection: string, schema:string, table: string, crteria?:QueryCriteria, mode:"table",newColumn?:KeyValuePair<string>
const QUERY_SOURCE = ["query.queries","query.source","query.sql","query.join","query.filter","query.todict","query.agg"] as const

const sysCol = ["CreationTime","UpdateTime","CreatedBy","UpdatedBy"];

const QueryStructure:ComplexObject = {name:"query", mode:"oneOf",type:[
    {mode:"",type:"object",name:"query.source",subType:{
        mode: {mode:"",name:"",type:"string",enum:["table"]},
        connection:{mode:"",name:"",type:"string"},
        schema:{mode:"",name:"",type:"string"},
        table:{mode:"",name:"",type:"string"},
        criteria:{
            mode:"" ,type:"object",name:"query.criteria",subType:{
                criteria: {
                    name:"", mode:"oneOf", type:[
                        {mode:"", type:"object",name:"query.filter", subType:{
                            key:{mode:"", type:"string",name:""},
                            doc:{mode:"", type:"any",name:""} as any
                        }},
                        {mode:"", type:"object",name:"query.groupfilter", subType:{
                            key:{mode:"", type:"string",name:"", enum:["$and","$or"]},
                            doc:{mode:"", type:"array",name:"", subType:{
                                key:{mode:"", type:"string",name:""},
                                doc:{mode:"", type:"any",name:""} as any
                            }} 
                        }}
                    ]
                }
            }
        },
        newColumn:{
            mode:"" ,type:"object",name:"",subType:{}
        }
    }},
    {mode:"",type:"object",name:"query.queries",subType:{
        mode: {mode:"",name:"mode",type:"string",enum:["query"]},
        query:{mode:"",name:"query",type:"string"}
    }},
    {mode:"",type:"object",name:"query.sql",subType:{
        mode: {mode:"",name:"mode",type:"string"},
        connection: {mode:"",name:"mode",type:"string",enum:["sql"]},
        sql:{mode:"",name:"sql",type:"string"}
    }},{
     mode:"" , type:"object",name:"query.join",subType:{
        mode:{mode:"",name:"",type:"string",enum:["normal","outer"]},
        key: {mode:"",type:"object",name:"",subType:{}},
        hierarchy:{mode:"",type:"boolean",name:""},
        left:{
            name:"",mode:"oneOf",type:QUERY_SOURCE.map(x=>{
                return {mode:"",name:x, type:"object", subType:undefined};
            })
        },
        right:{
            name:"",mode:"oneOf",type:QUERY_SOURCE.map(x=>{
                return {mode:"",name:x, type:"object", subType:undefined};
            })
        }
     }  
    },{
        mode:"", type:"object",name:"query.filter", subType:{
            mode:{mode:"",name:"",type:"string",enum:["filter"]},
            source:{mode:"oneOf",name:"",type:QUERY_SOURCE.map(x=>{
                return {mode:"",name:x, type:"object", subType:undefined};
            })},
            criteria:{
               mode:"" ,type:"object",name:"query.criteria",subType:{
                criteria: {
                    name:"", mode:"oneOf", type:[
                        {mode:"", type:"object",name:"query.filter", subType:{
                            key:{mode:"", type:"string",name:""},
                            doc:{mode:"", type:"any",name:""} as any
                        }},
                        {mode:"", type:"object",name:"query.groupfilter", subType:{
                            key:{mode:"", type:"string",name:"", enum:["$and","$or"]},
                            doc:{mode:"", type:"array",name:"", subType:{
                                key:{mode:"", type:"string",name:""},
                                doc:{mode:"", type:"any",name:""} as any
                            }} 
                        }}
                    ]
                },
                project: {mode:"", type:"strarray", subType:"string", name:""},
                group: {mode:"", type:"strarray", subType:"string", name:""},
                sum: {mode:"", type:"strarray", subType:"string", name:""},
                mnax: {mode:"", type:"strarray", subType:"string", name:""},
                min: {mode:"", type:"strarray", subType:"string", name:""},
                select:{mode:"", type:"string", name:"", enum:["first","last"]},
                order : {
                    mode:"", type:"object",name:"", subType:{ field: {mode:"", type:"string", name:""}, ascending: {mode:"", type:"boolean",name:""} }
                },
                pagination : {
                    mode:"", type:"object",name:"", subType:{ page_size: {mode:"", type:"number", name:""}, current_page: {mode:"", type:"number",name:""} }
                }
               }
            },
            newColumn:{
                mode:"" ,type:"object",subType:{},name:"Query Criteria",
            }
        }
    },{
        mode:"",type:"object",name:"query.todict",subType:{
            source:{mode:"oneOf",name:"",type:QUERY_SOURCE.map(x=>{
                return {mode:"",name:x, type:"object", subType:undefined};
            })},
            key:{mode:"",name:"",type:"string"},
            mode:{mode:"",name:"",type:"string",enum:["keyvalue"]},
        }
    },{
        mode:"",type:"object",name:"query.agg",subType:{
            source:{mode:"oneOf",name:"",type:QUERY_SOURCE.map(x=>{
                return {mode:"",name:x, type:"object", subType:undefined};
            })},
            mode:{mode:"",name:"",type:"string",enum:["agg"]},
            GroupBy:{mode:"",name:"",type:"strarray",subType:"string"},
            Func:{mode:"", name:"", description:"Agg Key "+["Min","Max","Range","Count","Avg","Sum"].join(", "),type:"object",subType:{

            }}
        }
    }
    

]}

const PARAMETER_QUERY: SimpleObject = {
    mode:"", type:"object", name:"", subType:{
        name: {mode:"", type:"string",required:true, name: ""},
        desc: {mode:"", type:"string",required:false, name: ""},
        query:QueryStructure
    }
};

function CheckFile(d:BODY_TYPE|FILE_TYPE): d is FILE_TYPE{
    const a:GroupFilterCriteria|null=null;
    return Buffer.isBuffer(d.data);
}
function GetData(data:BODY_TYPE, files:KeyValuePair<Buffer>,id?:string):CONFIG_TYPE {
    return Object.entries(data).reduce((p:CONFIG_TYPE,c)=>{
        const d=c[1];
        if(d===null || Array.isArray(d) || isElement(d)) { p[c[0]]=d; return p;}
        if(CheckFile(d)){
            files[`${id}.${c[0]}`] = d.data
            p[c[0]]=d.originalname;return p;
        }
        p[c[0]]=GetData(d,files,id?c[0]:`${id}.${c[0]}`);
        return p;
    },{})
}

function prepareData(driver:string,config:DATABASE_CONFIG<BODY_TYPE>, checkChange:boolean=false):Promise<DATABASE_CONFIG<DatabaseConfig> >{
    
    return new Promise((res,rej)=>{
        const d =DbDriver.drivers[driver];
        const cn=DbConnection.connections[config.id];
        if(!d)return rej({code:500,message:`${driver} not found`});
        if(checkChange && cn && (cn.driver.name()!==d.name()))return rej({code:500, message: "update connection database driver not allowed"});
        const files : KeyValuePair<Buffer> = {};
        const cfg :DATABASE_CONFIG<DatabaseConfig> = {id: config.id, config: GetData(config.config,files,config.id) as DatabaseConfig};
        (Object.keys(files).length?new Promise<void>(res=>fs.mkdir(`./data/${config.id}`,()=>{
            Promise.all(Object.entries(files).map(f=>new Promise<void>(res=>{
                fs.writeFile(`./data/${config.id}/${f[0]}`,f[1],()=>res());
            }))).finally(()=>res());
        })) : Promise.resolve()).finally(()=>{
            d.create(cfg.id, cfg.config).then(conn=>{
                conn.close().finally(()=>{
                    d.config().forEach(col=>{
                        const val = cfg.config[col.name];
                        if(val && col.type==="string" && col.SubType==="password"){
                            cfg.config[col.name] = "\t"+encrypt(`${val}`,SYSTEM_CONSTANT.SYSTEM_SECRET).toString("base64");
                        }
                    });
                    res(cfg);
                })
            }).catch(rej);
        })
    })
}
function connectDb(driver:string , name:string, config: BODY_TYPE):Promise<string>{
    return new Promise((res,rej)=>{
        const dr=new Date();
        if(DbConnection.connections[name])return rej({code:500, message:"connection already defined"});
        const d =DbDriver.drivers[driver];
        prepareData(driver, {id:name, config}).then(config=>{
            const s:iDatabaseConnection = {
                id:name, description:"", type: driver, active:1, config: config.config , CreatedBy:"system", UpdatedBy:"system",
                CreationTime:dr, UpdateTime: dr
            };
            DatabaseConnection.instance.insert(s).then(()=>{
                if(DbConnection.connections[name])return res("OK");
                d.create(name,config.config).then(c=>{
                    DbConnection.connections[name] = c;
                    res("OK");
                }).catch(er=>{
                    res("DB updated but unable to create connection");
                })
                
            }).catch(()=>{
                res("FAILED");
            })
        })
    });
}
function updateDb(driver:string , name:string, config: BODY_TYPE | {description?:string,active?:number}){
    return new Promise<string>((res,rej)=>{
        if(!DbConnection.connections[name])return rej({code:500, message:"connection does defined"});
        delete DbConnection.connections[name];
        const d =DbDriver.drivers[driver];
        prepareData(driver,{id:name, config},true).then(cfg=>{
            const ret = Object.assign({UpdatedBy:"system",UpdateTime: new Date()},cfg.config , {id:name,type:driver,description:config.description?`${config.description}`:undefined, active:config.active as number||1}) ;
            DatabaseConnection.instance.update(ret).then(a=>{
                if(DbConnection.connections[name])return res("OK");
                d.create(name,cfg.config).then(c=>{
                    DbConnection.connections[name] = c;
                    res("OK");
                }).catch(er=>{
                    res("DB updated but unable to create connection");
                })
            }).catch(rej);
        }).catch(rej);
    });
}
const POST = "Context broker Posting Service";
        
export default class ConnectionRoute<U extends string, T extends ProtectResponse<U>> extends WebController<U,T> {
    timer:KeyValuePair<NodeJS.Timeout> = {};
    shutdown(){
        Object.values(this.timer).forEach(n=>clearInterval(n));
        return Promise.resolve();
    }
    sending(proxy:iProxyRequest){
        return new Promise<void>(Res=>{
            SavedQuery.instance.read({criteria:{key:"id",doc:{key:"$eq",doc:proxy.query}}}).then(data=>{
                const y = data.data[0];
                if(y){
                    QueryData(y.query as any).then(data=>{
                        sending(data,proxy.context, proxy.servicePath,proxy.pipeline).finally(()=>{
                            Res();
                        })
                    }).catch(Res);

                }else{
                    Res();
                }
            })
        })
    }
    

    constructor(app: express.Router, protect?:KeyValuePair<Protection<U,T>> ){
        super(app,"/database")
        Object.entries(DbDriver.drivers).forEach(x=>{
        
            const CC =x[1].config().reduce((p:KeyValuePair<QueryParameter<any>|ComplexObject>,c)=>{
                switch(c.type){
                    case "string":
                        if(c.SubType==="password"){
                            p[c.name] = {mode:"", type:{
                                type:c.type,format:"password"
                            }, name:c.name, required:  c.isRequried };break;
                        }
                    case "boolean":
                    case "integer":
                    case "date":
                    case "number":p[c.name] = {mode:"", type:c.type, name:c.name, required: c.isRequried};break;
                    case "file": p[c.name]={mode:"", type:c.type, name:c.name, required: c.isRequried};break;
                    case "dropdown": p[c.name] = {mode:"", type:"string", name:c.name, enum: c.options, required: c.isRequried};break;
                    case "options":p[c.name] = {mode:"", type:"strarray",enum: c.options, name: c.name , required: c.isRequried};break;
                }
                return p;
            },{});
            this.addRoute<{},{},{},DATABASE_CONFIG<BODY_TYPE>>("/db/"+x[0],"post",cb=>{
                if(!cb.body?.id)throw {code:500,message:"name not defined"};
                return connectDb(x[0],cb.body?.id,cb.body?.config);
            },{
                body: {
                    mode:"", type:"object", name: "", subType:{
                        id: {name: "id",mode:"", type:"string", required:true},
                        config:  {name:x[0]+".config",mode:"", type:"object" ,subType: CC , required:true}
                    }
                },
                operationId:randomUUID(), response:{}, tag:"Data Entity DatabaseConnection",deprecated:false
            } );
            this.addRoute<{},{id:string},{},{config:BODY_TYPE | {description?:string, active?:number}}>("/db/"+x[0],"put",cb=>{
                return updateDb(x[0],cb.param.id,cb.body||{});
            },{
                param:[{mode:"", type:"string",name:"id", required:true}],
                body: {
                    mode:"", type:"object", name: "", subType:{
                        config: {name:x[0]+".config",mode:"", type:"object" ,subType:CC, required:true},
                        description:{name:"", mode:"", type:"string"},
                        active:{name:"", mode:"", type:"number"}
                    }
                },
                operationId:randomUUID(), response:{}, tag:"Data Entity DatabaseConnection" ,deprecated:false
            } )
        })
        
        
        tableCurdRoute(this,DatabaseConnection.instance,"db",{
            query:{
                callback:(data)=>new Promise(res=>{
                    DatabaseStatus.instance.read({}).then(o=>{
                        const r = (o.data||[]).reduce((p:KeyValuePair<{status:string, update:Date}>,c)=>{
                            p[c.id] = {status:c.status, update:c.update};
                            return p;
                        },{});
                        res((data||[]).map((x : any)=>{
                            x.config=undefined;
                            return Object.assign(x,r[x.id])
                        }));
                    })
                }),out:{config:"del",status:{name:"",type:"string"}, update:{name:"", type:"string"}}
            },
            del:{
                pre:(data)=>Promise.resolve(data.id==="@SYSTEM@"?null:{})
            }
        },"RDI");

        tableCurdRoute<iSavedQuery,iSavedQuery,iSavedQuery>(this,SavedQuery.instance,"query",{
            tag:"Database Queries",
            insert:{
                pre:(data)=>new Promise(res=>{
                    QueryData(data.query as any).then(x=>{
                        res(data);
                    }).catch(()=>res(null));
                }),
                sync:standard_sync([],{query:QueryStructure})
            },
            update:{
                pre:(data)=>new Promise(res=>{
                    QueryData(data.query as any).then(x=>{
                        res(data);
                    }).catch(()=>res(null));
                }),
                sync:standard_sync([],{query:QueryStructure})
            },id : {
                out:{query:QueryStructure},
                query:[{name:"query", type:"boolean"}],
                callback:(data,web: WebEndPoint<{},{},{query:boolean}>)=>new Promise((res,rej)=>{
                    if(web.query.query && data){
                        const func = data.query as QueryFunctions;
                        return QueryData(func).then(c=>{
                            res(c);
                        }).catch(rej)
                    }
                    res(data);
                }), ret:[
                    {code:201, header:"application/json", content:{name:"", type:"array", subType:{},mode:""}}
                ]
            },

        });

        tableCurdRoute<iProxyRequest,iProxyRequest,iProxyRequest>(this, ProxyRequest.instance,"proxy",{
            insert:{ 
                pre: (d)=>{
                    return Promise.resolve((d.interval||1)<1?null:d)
                },callback:(d,req)=>{
                    return new Promise(Res=>{
                        
                        if(d.interval!==null) {
                            const t:number = d.interval;
                            this.timer[d.id] = setInterval(() => {
                                this.sending(d).finally(()=>{})
                            }, t * 1000);
                        }
                        this.sending(d).finally(()=>{
                            Res(d);
                        })
                    })
                }
            },update:{
                pre: (d)=>{
                    return Promise.resolve((d.interval||1)<1?null:d)
                },callback:(d,req)=>{
                    if(this.timer[d.id])clearInterval(this.timer[d.id]);
                    return new Promise(Res=>{
                        if(d.interval!==null) {
                            const t:number = d.interval;
                            this.timer[d.id] = setInterval(() => {
                                this.sending(d).finally(()=>{})
                            }, t * 1000);
                        }
                        this.sending(d).finally(()=>{
                            Res(d);
                        })
                    })
                }
            },del:{
                callback:(d)=>{
                    if(this.timer[d.id])clearInterval(this.timer[d.id]);
                    return Promise.resolve(d);
                }
            }
        })


        
    
    this.addRoute<{}>("/driver","get",()=>{
        return Promise.resolve(Object.keys(DbDriver.drivers))
    },{
        tag:"Database", operationId:randomUUID(), deprecated:false, response:{
            200:[{response:{
                response:{name:"",type:"strarray",subType:"string",example:JSON.stringify(Object.keys(DbDriver.drivers))}
            }},""],
        }
    } );
/*
    //#region driver
    @response("200", FromObject("",Object.keys(DbDriver.drivers)))
    @endPoint("get","/driver",{tag:"Database"})
    driver(meta:WebEndPoint<{},undefined,{}>){
        return Object.keys(DbDriver.drivers);
    }
    //#endregion

    //#region driverInfo
    @response("200", 
        FromObject("DriverDetails",Object.entries(DbDriver.drivers)[0][1].config().map(c=>{
            return {name:c.name, type: c.type, required: c.isRequried};
        })))
    @param("id","string",{required:true, opts:Object.keys(DbDriver.drivers) })
    @endPoint("get","/driver",{tag:"Database"})
    driverInfo(meta:WebEndPoint<{},{id:string},{}>){
        const x = DbDriver.drivers[meta.param.id];
        if(!x)throw { code: 404, message:"Driver not found" }
        return x.config().map(c=>{
            return {name:c.name, type: c.type, required: c.isRequried};
        })
    }
*/
    }
    id(): string {  return "Connectors" }

    @param("id","string",{required:true})
    @endPoint("post","/trigger",{tag:POST})
    trigger(meta:WebEndPoint<{},{id:string}>){
        return new Promise((Res,Rej)=>{
            ProxyRequest.instance.read({criteria:{key:"id",doc:{key:"$eq",doc: meta.param.id}}}).then(ds=>{
                const d=ds.data[0];
                if(!d)return Rej({code:404,message:"no proxy request found"});
                if(this.timer[d.id])clearInterval(this.timer[d.id]);
                if(d.interval!==null) {
                    const t:number = d.interval;
                    this.timer[d.id] = setInterval(() => {
                        this.sending(d).finally(()=>{})
                    }, t * 1000);
                }
                this.sending(d).finally(()=>{
                    Res(d);
                })
            })
            
        })
    }
    @endPoint("get","/verify",{tag:"Database",description:"check for unclose database connection"})
    getTag(meta:WebEndPoint){
        const x=(MemoryCache.instance?MemoryCache.instance.flush():Promise.resolve())
        return new Promise<any>(res=>{
            x.finally(()=>{
                res(DbConnection.__flag);
            })
        }) 
    }
    //#endregion

    //#region TEST_PROXY
    @body((PARAMETER_QUERY.subType||{})["query"] as any)
    @endPoint("post","/test",{tag:"Database Queries"})
    testQuery(config:WebEndPoint<{},{},{},any>){
        const js : QueryFunctions = config.body
        return new Promise((res,rej)=>{
            QueryData(js).then(d=>{
                res(d)
            }).catch((ex)=>{
                rej({code:500,message:ex});
            })
        })
    }
    //#endregion







}