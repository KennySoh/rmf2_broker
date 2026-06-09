
import http from "http"

import express, { Application } from "express";
import { ProtectResponse, WebController, Protection, SwaggerManager, sequential, DefaultSwaggerHeader, setEnv, getLog, SYSTEM_CONSTANT, Broadcast, all_status } from "@rmf/sharedlibrary";
import { WebModule } from "./WebModule";
import { getConnectionConfig, getPublishConfig, getStreamConfig } from "./utility/database";
import log4js from "log4js"
import cors  from "cors"
import {Server} from "socket.io"
import {DbDriver,DbConnection, StreamDriverFactory, Streamer, PublishInstance, StreamerEvent}  from "@rmf/drivers"
import {load} from "js-yaml"
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";
import { AvailCacheTemplate, dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";
import { StreamConfig } from "@rmf/drivers/source/streamer/driver";
import {Logger} from "log4js"
import { initiate as StreamerInit } from "@rmf/eventdriver";
import {  PublishDriverFactory } from "@rmf/drivers";
import { PublishConfig } from "@rmf/drivers/source/publisher/driver";

const SYSTEM_DB_NAME =SYSTEM_CONSTANT.SYSTEM_DB_NAME
//const sysEventName = process.env.SYSTEM_EVENT_NAME?process.env.SYSTEM_EVENT_NAME : "@SYSTEM@";
//const sysConfigEventName = ["@CONFIG_EVENT@","@RECEIVE@"];

const PORT = parseInt(process.env.PORT||"4001");
const cache : AvailCacheTemplate = {
    data:{},
    status:{}
}
function getCache(){
    return cache;
}

export class WebApp<S extends string, USER extends ProtectResponse<S>>{
    private __connection!:DbConnection;
    static instance : WebApp<any,any> ;
    readonly logger : {[key in "local"|"network"]:Logger} ;
    readonly driver:string
    readonly dbConfig: DatabaseConfig;
    get connection (){ return this.__connection;}
    private set connection(v:DbConnection){ this.__connection = v;}
    readonly app: Application 
    readonly modules:WebModule<S,USER,KeyValuePair<element_type[]|element_type|null>>[] = [];
    readonly name:string;
    readonly publisher : KeyValuePair<Broadcast> = {};
    get id() { return `${this.name}-${SYSTEM_CONSTANT.HOST}`};
    initEvent:  ((conn: DbConnection)=>Promise<void>)[] = [];
    
    initWebRoute: {protect:((app: Application)=>Promise<void>)[], unprotect:((app: Application)=>Promise<void>)[] } = {protect:[], unprotect:[]};
    controller: WebController<S,USER>[] = [];
    protected server// = http.createServer(app);
    protected io;// = new Server(server);
        
    protection: KeyValuePair< Protection<S,USER>>={};
    
    private __protect:KeyValuePair<()=>Promise<Protection<S,USER>>>={};
    protected constructor(name:string,db:{driver:string,config:DatabaseConfig}, app?:express.Application){
        this.name=name;
        this.app = app || express() as any;
        this.driver=db.driver;
        this.dbConfig = db.config;
        this.server = http.createServer(this.app);
        this.io = new Server(this.server);
        WebApp.instance=this;
        this.logger={ network: getLog(), local: getLog("local")};
    }
    get SysConnName()  {return SYSTEM_DB_NAME;}

    private getConnection(conn:DbConnection, check:boolean){
        return new Promise<DbConnection>((res,rej)=>{
            conn.connect().then((q)=>{
                if(check){
                    q.close().finally(()=>{
                        q ? res(conn) : rej("unable to connect system database")
                    })
                }else{
                    if(q){
                        res(q)
                    }else{
                        rej("unable to connect system database")
                    }
                }
                
            }) .catch(ex=>{
                rej(ex);
            })
        });
    }

    SysConnection(check?:boolean) { 
        if(this.connection)return this.getConnection(this.connection,!!check);
        return new Promise<DbConnection>((res,rej)=>{
            const db = DbDriver.drivers[this.driver];
            if(!db){
                this.logger.network.error("System DB connection driver not found");
                return rej("System DB failed");
            }
            db.create(SYSTEM_CONSTANT.SYSTEM_DB_NAME,this.dbConfig).then(e=>{
                if(!e)return rej("System DB connection error");
                this.connection = e;
                res(this.getConnection(e,!!check));
            })
        });
    }

    addProtection(label:string, create:()=>Promise<Protection<S,USER>>){
        this.__protect[label]=create;
    }
    addWebModule(callback:(app: WebApp<S,USER>)=>WebModule<S,USER>){
        callback(this);
    }
    
    temp:{type: string, id: string,  data:  Buffer|GENERIC_DATA_TYPE, timestamp: Date ,topic:string[]|null}[] = [];


    sendEvent (type: string, id: string,  data:  Buffer|GENERIC_DATA_TYPE, timestamp: Date ,topic:string[]|null){
        const u = this.publisher[type] || this.publisher[SYSTEM_CONSTANT.SYSTEM_EVENT_NAME];
        if(u){
            const ee=u;
            this.temp.splice(0,this.temp.length).forEach(a=>{
                ee(a.type,a.id, a.data, a.timestamp,a.topic);
            })
            u(type,id,data,timestamp,topic);
        }else{
            if(this.temp.length<SYSTEM_CONSTANT.QUEUE_SIZE.default){
                this.temp.push({type, id,data,timestamp,topic});
            }
        }
    };

    private setPublisher(driver:string, name:string, config:PublishConfig){
        const p = PublishDriverFactory.driver[driver];
        return new Promise<void>(Res=>{
            if(!p)return Res();
            p.create(name,config).connect(true).then(dx=>{
                const br : Broadcast = (a,b,c,d,e)=>dx.update_data(a,b,c,d,e);
                this.publisher[name]=br;
                Res();
            }).catch(()=>Res());
        })
    }

    getEventCallback(...publisher:{driver:string, name:string,config:PublishConfig}[]){
        return new Promise<Broadcast|null>((res,rej)=>{
            const qq = publisher.filter(x=>!PublishDriverFactory.instances[x.name])
            sequential(...qq.map(e=>()=>new Promise<void>(res=>{
                return this.setPublisher(e.driver,e.name,e.config).finally(res);
            }))).then(a=>{
                res(this.sendEvent.bind(this));
            })
        })
    }
    getListener(...streamer:{driver:string, name:string, config:StreamConfig}[]){
        return new Promise<void>((res,rej)=>{
            const qq = streamer.filter(x=>!Streamer.instance[x.name] && StreamDriverFactory.driver[x.driver] );
            
            sequential(...qq.map(e=>()=>new Promise<void>((res,rej)=>{
                StreamDriverFactory.driver[e.driver].connect(e.name,e.config).then(c=>{
                    c.subscribe().then((s)=>{
                        res();
                    }).catch(()=>{
                        c.close("").finally(()=>{
                            rej();
                        })
                    })
                })
            }))).then(a=>{
                res();
            }).catch(rej);
        })
    }

    addInitiate(event: (conn: DbConnection)=>Promise<void>){
        this.initEvent.push(event.bind(this));
    }
    addWebRoute(event: (conn: Application)=>Promise<void>, protect?:boolean){
        (protect? this.initWebRoute.protect : this.initWebRoute.unprotect).push(event.bind(this));
    }

    addWebController(protect:boolean,controller:(app:Application,...args:any[])=>WebController<S,USER>,...args:any[]){
        (protect? this.initWebRoute.protect : this.initWebRoute.unprotect).push(  (app: Application)=>new Promise<void>(res=>{
            this.controller.push( controller(app, ...args));
            res();
        }));
    }
    
    
    run( port?:number, callback?:()=>Promise<void> ){
        return new Promise<this>((res,rej)=>{
            this.sendEvent("status",this.id, {status:"created"},new Date(),null);
            this._run(port,callback).then(()=>{
                this.sendEvent("status",this.id,{status: "connected"},new Date(),null);
                res(this);
            }).catch(ex=>{
                this.sendEvent("status",this.id,{status:"error"},new Date(),null)
                rej(ex);
            })
        })
    }
    websSocketIo(name:string, msg:JSONObject,type?:string){
        if(name!=="swagger"){ 
            this.logger.network.info("--emitting",`-c-${name}`,msg);
        }
        console.log(name,msg);
        this.io.emit(`-c-${name}`,msg);
        if(type){
            this.io.emit(`-c-${name}:${type}`,msg);
            this.io.emit(`-t-${type}`,msg);
        }
    }
    dataCallback (type: string, id: string, topic:string, host:string, data: JSONObject|JSONArray|element_type[]|element_type |Buffer, timeStamp: Date, noCommit?: boolean){
        this.modules.forEach(x=>{
            x.dataCallback(type,id,topic,host,data,timeStamp,noCommit);
        })
    }
    statusCallback(type: "streamer" | "publisher" | "notify" | "storage" | "app" | "database", id: string, status: all_status, timestamp: Date) {
        this.modules.forEach(x=>{
            x.statusCallback(type,id,status,timestamp);
        })
    }
    private _run( port?:number, callback?:()=>Promise<void> ){
        const _PORT = port||PORT;
        const app=this.app;
        app.use(express.json());
        app.use(express.urlencoded());
        app.use(cors());

        app.get("/:model/context.jsonld",(web:express.Request<{model:string},{},{}>,resp)=>{
            fetch(`http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/context/model/${encodeURIComponent(`${web.params.model}`)}?sys=true&yaml=true`).then(data=>{
                data.text().then(k=>{
                    try{
                        const js:any = load(k) ;
                        const schema:KeyValuePair<any> = ((Object.values(js)[0]||{}) as any)?.properties||{};
                        const aay=Object.entries(schema).reduce( (p:KeyValuePair<string>, _c:[string,any ] )=>{
                            const c=_c;
                            switch(`${c[1]?.type||""}`){
                                case "string":{
                                    if(c[1].format==="date-time "){
                                        p[c[0]] = "https://schema.org/DateTime";
                                    }else{
                                        p[c[0]] = "https://schema.org/Text";
                                    }
                                    return p;
                                }
                                case "number":{
                                    p[c[0]] = "https://schema.org/Number";
                                    break;
                                }
                                case "boolean":{
                                    p[c[0]] = "https://schema.org/Boolean";
                                    break;
                                }
                                default:
                                    p[c[0]] = "https://schema.org/Text";
                            }
                            
                            return p;
                        },{});      
                        resp.send({"@context":aay});
                    }catch(Ex){
                        resp.send({"@context":[]});
                    }
                })
            }).catch(ex=>{
                resp.send({"@context":[]});
            })
        });

        const mgr = new SwaggerManager();
        
        return new Promise<this>((res,rej)=>{
            this.SysConnection().then((conn)=>{
                this.logger.network.debug("system database connection setup");
                sequential(...Object.entries(this.__protect).map(x=>()=>new Promise<void>(res=>{
                    x[1]().then(a=>{
                        this.protection[x[0]]=a;
                        res();
                    })
                })),...this.modules.map(x=>{
                    return ()=>new Promise<void>(res=>{
                        if(x.websocketReceive){
                            const y = x.websocketReceive.bind(x);
                            this.io.on(`-s-${x.name}`,(msg:JSONObject)=>{
                                y(msg);
                            })
                        }
                        x.setup().finally(()=>{
                            res();
                        })
                    })
                }),
                ...this.initWebRoute.unprotect.map(x=>{
                    return ()=>x(app);
                }),...this.initEvent.map(x=>{
                    return ()=>x(conn)
                })).then(()=>{
                    this.logger.network.debug("web route created successfully");
                    conn.close("FLAG").finally(()=>{
                        const vpc = Object.entries(this.protection);
                        if(vpc.length && this.initWebRoute.protect.length){
                            app.use((req, resp, next)=>{
                                
                                vpc.reduce((p:Promise<USER|null>,c)=>new Promise((res,rej)=>{
                                    p.then(ok=>{

                                        if(ok)return res(ok);
                                        c[1].protect(req, resp,next).then(v=>{
                                            v.name=c[0];
                                            res(v);
                                        }).catch(ex=>{
                                            res(null);
                                        })
                                    },rej);
                                }),Promise.resolve(null)).then(x=>{
                                    resp.locals.auth = x;
                                    next();
                                }).catch(err=>{
                                    resp.status(403).send("Authorization unknown error")
                                })
                            })
                        }
                        sequential(...this.initWebRoute.protect.map(x=>{
                            return ()=>x(app);
                        })).finally(()=>{
                            Object.entries(WebController.allEndPoint).forEach(x=>{
                                mgr.addEndPoint(x[0],...x[1]);
                            })
                            this.logger.local.debug("preparing swagger configuration");




                            const sw = WebController.serveSwagger(mgr,this.app._router,"/docs",{
                                info:{
                                    title: `Swagger file for RMF`, description: `Swagger file for ${this.name} `
                                }
                            });
                            app.get("/swaggrer.json",(req,resp)=>{
                                resp.send(sw);
                            });
                                /*createSwagger(process.env.OIDC_URL||"https://localhost:43398",  sw,[]).then((swagger:any)=>{
                                    app.use("/docs",swaggerUi.serve,(a:express.Request,b:express.Response,c:NextFunction)=>{
                                        const sw1 = getSwagger();
                                        c();
                                    }, swaggerUi.setup(getSwagger()));
                                    app.use("/",(req,resp)=>resp.redirect("/docs"));
                                */
                                  
                                 
                            (callback?callback():Promise.resolve()).finally(()=>{
                                
                                app.use((r,q,n)=>{
                                    q.status(404).send("not found");
                                })
                                this.server.listen(_PORT, () => {
                                    res(this);
                                });
                            })
                        
                            
                        })
                    }).catch(ex=>{
                        this.logger.network.error(ex);
                    })

                }).catch((ex)=>{
                    this.logger.network.error("Web App Error",ex);
                    conn.close().finally(()=>{
                        rej();
                    });
                })
            });
        });
    } 
    static GetWebApp<A extends string,USER extends ProtectResponse<A>>(dbStr:string, stream:string, publish:string, statusCb?:statusCallback,datacallback?: dataCallback,app?: express.Application,name?:string){
        return new Promise<WebApp<A,USER>>((res,rej)=>{           
            setEnv();
            const logger=getLog();
            const conn = getConnectionConfig(dbStr);
            conn || logger.error("Error parsing DB ",dbStr);
            if(conn===null){
                logger.error("Unable to connect system DB");
                return rej();
            }
            const wb = new WebApp<A,USER>(name || process.env.APP_NAME||"web_app",conn );
            function _dataCallback (type: string, id: string, topic:string, host:string, data: JSONObject|JSONArray|element_type[]|element_type |Buffer, timeStamp: Date, noCommit?: boolean){
                wb.dataCallback(type,id,topic,host,data,timeStamp,noCommit);
                if(datacallback)datacallback(type,id,topic,host,data,timeStamp,noCommit);
            }
            function _statusCallback(type: "streamer" | "publisher" | "notify" | "storage" | "app" | "database", id: string, status: all_status, timestamp: Date) {
                wb.statusCallback(type,id,status,timestamp);
                if(statusCb)statusCb(type,id,status,timestamp);
            }
            StreamerInit(_dataCallback, _statusCallback, getCache).finally(()=>{
                const stm = getStreamConfig(stream);
                const pub = getPublishConfig(publish);
                stm || logger.error("Error parsing streamer ",stream);
                pub || logger.error("Error parsing publisher ",publish);
                if(conn===null || stm===null || pub===null)return rej("system db failed");
                stm.name=SYSTEM_CONSTANT.SYSTEM_EVENT_NAME;
                pub.name=SYSTEM_CONSTANT.SYSTEM_EVENT_NAME;
                wb.getEventCallback(pub).then((br)=>{
                    wb.getListener(stm).then(()=>{
                        logger.info("Streamer instance set up ",Object.keys(Streamer.instance))
                        
                        logger.info("Publisher instance set up ",Object.keys(PublishDriverFactory.instances))
                        res(wb);
                    })
                })
                
            
            }).catch((ex)=>{
                logger.error("System DB connection error",ex);
                rej(ex);
            });
            
        })
    }
    shutdown(){
        return Promise.all(this.modules.map(c=>c.shutdown())).finally(()=>{
            log4js.shutdown(()=>{
                console.log("APPLICATION CLOSED")
            })
            StreamerEvent.removeAllListeners();
        })
    }
}

process.on("SIGTERM", ()=>{
    WebApp.instance.shutdown();
    
});