import express, { Application } from "express"
import { MemoryCache, StreamingEvent, GetConfigMap, WebApp, WebModule,  } from "@rmf/webappmodule";
import Route from "./routes/route"
import { initiate, getModel, OrionDataModel, EventDataModel } from "./entities";
import { DbConnection } from "@rmf/drivers";
import { getLog, ProtectResponse, Broadcast, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { _MATCHING_O } from "@rmf/webappmodule/source/defiition";
import { getDataModel } from "./OrionUtility";
import { ConvertExecutableMap } from "@rmf/webappmodule/source/utility/data_model";

export interface CONFIG extends KeyValuePair<element_type[]|element_type| null> {
    REDIS_HOST:string,
    REDIS_DB:number|null,
}
export type DATA_SINK = {
    rootUrl:string,
    type   :"ld"|"v2"|"keyvalue",
    context:string[]
}|{
    type:"event", publisher:string, topic:string[]|null
};

export type PIPELINE= { model:string, match:KeyValuePair<_MATCHING_O>, context:string[]}
type BROKER = KeyValuePair<{sink:string[]}|null> ;

const logger=getLog()
const local=getLog("local")

const schema = process.argv.filter(s=>s.startsWith("-sch=")).map(x=>x.substring(5))[0] || process.env.SCHEMA || "SYSTEM"

const DEFAULT_REDIS_DATABASE=15
export const Pipeline:KeyValuePair<PIPELINE|null>= {};
const typePipe:BROKER={};
const sinks : KeyValuePair<DATA_SINK> = {};
export {YamlModel} from "./entities"
export function getSink(){ return sinks;}
export function getPipeline(pipeline:string){
    return new Promise<PIPELINE|null>((res,rej)=>{
        if(Pipeline[pipeline]|| Pipeline[pipeline]===null)return res(Pipeline[pipeline]);
        OrionDataModel.instance.read({criteria:{key:"id",doc:{key:"$eq",doc:pipeline}}}).then(da=>{
            const m=da.data[0];
            const t = m?.data;
            if(!t){logger.error("data pipeline not found and data not transformed "+pipeline);return res(null);}
            const a = GetConfigMap(t);
            const y={
                match:a,
                model: m.modelName,
                context:m.context||[],
                path:m.servicePath||"/"
            }
            
            Pipeline[pipeline]=y;
            res(y);
        }).catch(()=>{
            rej(null);
        })
    })
}
export function getBroker(uu:number,type:string[]){
    
    return new Promise<BROKER>(res=>{
        type=type.filter(x=>!typePipe[x] || typePipe[x]===null);
        if(type.length===0)return res(typePipe);
        const cr:FilterCriteria[] = type.map<FilterCriteria>(x=>({key:"id",doc:{key:"$eq",doc:x}}));
        getModel().TypePipeline.read({criteria:cr.length===1?cr[0]:{key:"$or",doc:cr}}).then(a=>{
            logger.debug(uu,a)
            a.data.forEach(a=>{
                typePipe[a.id]={sink:a.sink}
            })
            res(typePipe);
        }).catch(ex=>{
            res(typePipe)
            logger.error(ex);
        })
    })
}
/*
//If Pipe line is defined, expected KeyValue, otherwise data are expected NGSI-V2 standard.
function getDzzzata(pipe:string|undefined, _data:JSONObject[], broadcast:Broadcast){
    local.debug(pipe,_data?.length);
    return new Promise<void>(rr=>{
        (pipe?getPipeline(pipe):Promise.resolve(null)).then(a=>{
            const message:KeyValuePair<string> = {};
            const func = (a:any) => ({})
            const data = _data||[];

            const ngsi=(a?data.map<any>(d=>UpdateModel(a.match,{},"v2")):data).reduce((p:KeyValuePair<JSONObject[]>,c)=>{
                if(!c.type)return p;
                const y= (p[c.type]||[]);
                y.push(c);
                p[c.type]=y;
                message[c.id]=c.type;
                return p;
            },data.reduce((p:KeyValuePair<JSONObject[]>,c)=>{
                if(c.type && c.id){
                    const type=`${c.type}`
                    const y= (p[type]||[]);
                    y.push(c);
                    p[type]=y;
                    message[`${c.id}`]=type;
                }
                return p;
            },{}));
            const time=new Date();
            broadcast("@DATA_CHANGE",`${time.getTime()}`,message,time);
            getBroker(Object.keys(ngsi)).then(()=>{
                const resp = Object.entries(ngsi).reduce((p:KeyValuePair<{url:string,mode:"mq"|"ld"|"v2"|"keyvalue",context:KeyValuePair<boolean>, data:JSONObject[]}>,c)=>{
                    const [type, data] = c;
                    local.debug(typePipe,type,ngsi)
                    const _sink = (typePipe[type]?.sink)||[]
                    if(!_sink.length || !data.length) return p;
                    _sink.forEach(s=>{
                        const asink=sinks[s];
                        if(asink.type==="event"){
                            const d=new Date();
                            const key="mq";
                            p[key] ={url:"",path:asink.eventName,mode:"mq",context:{}, data:[]};
                        }else{
                            const key = asink.type + "\t"+ asink.rootUrl
                            const u = p[key]||{url:asink.rootUrl, mode:asink.type,context:{}, data:[]};
                            u.context = asink.context.reduce((p,c)=>{
                                p[c]=true;
                                return p;
                            },u.context)
                            switch(asink.type){
                                case "v2": u.data.push(...data); 
                                
                                break;
                                case "keyvalue": u.data.push(...data.map(x=>Object.entries(x).reduce((p:any,c:any)=>{
                                    const tt = c[1]?.type;
                                    const o  = c[1]?.value||c[1];
                                    
                                    if(tt==="DateTime" && o?.length){
                                        if(o)p[c[0]] = new Date(o).toISOString();
                                    }else{
                                        p[c[0]]=o;
                                    }
                                    return p;
                                },{"@timestamp":new Date().toISOString()}))); break;
                                case "ld":
                                    u.data.push(...data.map(x=>func(x))); break;
                            }
                            p[key]=u;
                        }
                    })
                    return p;
                },{});

                const m = Object.values(resp).map(x=>new Promise<void>(res=>{
                    const tim=new Date();
                    const headers=new Headers();
                    headers.append("content-type","application/json");//,x.path?.length?{"Fiware=ServicePath":x.path}:{})
                    function _f(url:string,a:any){
                        return fetch(url,a);
                    }
                    switch(x.mode){
                        case "mq":
                            broadcast("DATA_EVENT",x.path?.length?x.path:`@EVENT_BROADCAST-${tim.getTime()}`,x.data as any,tim);
                            return Promise.resolve();
                        case "v2":
                            if(x.path?.length)headers.append("Fiware=ServicePath",x.path);    
                            return _f(`${x.url}/v2/op/update${pipe?"":"?options=keyValues"}`,{
                                method:"post",body:JSON.stringify({actionType:"append",entities:  x.data}), headers
                            }).then((e)=>{
                                res();
                            }).catch(Ex=>{
                                logger.error(Ex);
                            })
                        case "keyvalue":
                            if(x.path?.length)headers.append("Fiware=ServicePath",x.path);    
                            return _f(`${x.url}/logger/${a?.model?encodeURIComponent(a.model):""}`,{
                                method:"post",body:JSON.stringify(x.data), headers
                            }).finally(()=>{
                                res();
                            })
                        case "ld":
                            if(x.path?.length)headers.append("Fiware=ServicePath",x.path);    
                            const ct = (Object.keys(x.context)[0])||`http://${process.env.HOST_EVENT_MGR}:${process.env.PORT}/context/context.jsonld`;
                            local.debug(ct);
                            headers.append("Link",`<${ct}>; rel="http://www.w3.org/ns/json-ld#context"; type="application/ld+json"` );
                            headers.append("Accept","application/ld+json");
                            return _f(`${x.url}/ngsi-ld/v1/entityOperations/upsert`,{
                                method:"post",body:JSON.stringify(x.data), headers
                            }).then((e)=>{
                                e.text().then(t=>{
                                    logger.log(t);
                                    res();
                                })
                                
                            }).catch(Ex=>{
                                logger.error(Ex);
                                res();
                            })
                    }
                    
                }))
                m.length===0?Promise.all(m).finally(rr):rr();
            });
        }).catch(()=>{
            logger.error("unable to receive pipeline")
            rr();
        })
    });
}
*/
export default class DataConnectModule<S extends string,U extends ProtectResponse<S> > extends WebModule<S,U,CONFIG>{
    shutdown(): Promise<void> {
        return MemoryCache.instance.close();
    }
    broadcast:Broadcast;
    get name(){return "orion"}
    constructor(app: WebApp<S,U>, config: CONFIG, sink?:KeyValuePair<DATA_SINK>){
        super(app,config)
        this.broadcast = (type,id,data,timestamp,topic)=>app.sendEvent(type,id,data,timestamp,topic)
        initiate(this.broadcast);
        Object.assign(sinks, sink||{},{
            "ngsi-v2":{rootUrl:`http://${process.env.HOST_NGSI_V2}:${process.env.PORT_NGSI_V2}`, type:"v2", context:[] },
            "ngsi-ld":{rootUrl:`http://${process.env.HOST_NGSI_LD}:${process.env.PORT_NGSI_LD}`, type:"ld", context:[] },
            "system_event":{type:"mq",publisher:SYSTEM_CONSTANT.SYSTEM_EVENT_NAME,topic:null},
            "logger":{rootUrl:`http://${process.env.HOST_LOGGER}:${process.env.PORT_LOGGER}`, type:"keyvalue", context:[] },
        }  )
    }

    dataCallback(type: string, id: string, topic: string, host: string, data: JSONObject | JSONArray | element_type[] | element_type | Buffer, timeStamp: Date, noCommit?: boolean): void {
        if(type===SYSTEM_CONSTANT.SYSTEM_EVENT_NAME && topic===SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE){
            StreamingEvent.emit(SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE,JSON.stringify({type,id,data,timeStamp,topic,host}));    
        }
    }
    
    
    setupSystemDatabase(conn: DbConnection): Promise<void> {
        return new Promise<void>((res1,rej)=>{
            res1();
        })
    }
    setupWebRoute(app: Application, protect?:boolean): Promise<void> {
        
        return new Promise((res,rej)=>{
            //const root = Array.isArray(this.config.ORION_ROOT)?this.config.ORION_ROOT:[this.config.ORION_ROOT]
            //createRoute(app,this.SendEvent,"/orion","Orion Context Broker",root).then(res).catch(rej);
            EventDataModel.instance.read({}).then(d=>{
                const t=d.data.reduce((x:KeyValuePair<KeyValuePair<_MATCHING_O>>,y)=>{
                    x[y.id]=GetConfigMap( y.data);
                    return x;
                },{});
                new Route(app,sinks,undefined,t,sinks,this.broadcast);
                res();
            }).catch(rej);
            
        });
    }
    _setup(): Promise<void> {
        const m=getModel();
        return new Promise(Res=>{

            logger.log("RECEIVING EVENT OrionBroker");
            StreamingEvent.addListener(SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE,(args:string)=>{
                try{
                    const cfg:{type:string,id:string,data:{type:string,id:string,host:string,data:KeyValuePair<"insert"|"update"|"delete"> ,"timestamp":number},"time":string,"topic":string,"host":string} = JSON.parse(args);
                    if(m.TypePipeline.eventId===cfg.id){
                        const yf = Object.entries(cfg.data.data);
                        yf.filter(x=>x[1]==="delete").forEach(x=>typePipe[x[0]]=null);
                        const u = yf.filter(x=>x[1]!=="delete").map(f=>f[0]);
                        const ff = u.map<FilterCriteria>(x=>({key:"id",doc:{key:"$eq",doc:x}}));
                        if(u.length)m.TypePipeline.read({criteria:ff.length===1?ff[0]:{key:"$or",doc:ff}}).then(da=>{
                            u.forEach(a=>typePipe[a[0]]=null);
                            da.data.forEach(a=>{
                                typePipe[a.id]={sink:a.sink}
                            })
                        });
                    }
                    if(cfg.id===m.OrionDataModel.eventId){
                        const yf = Object.entries(cfg.data.data);
                        yf.filter(x=>x[1]==="delete").forEach(x=>typePipe[x[0]]=null);
                        const u = yf.filter(x=>x[1]!=="delete").map(f=>f[0]);
                        const ff = u.map<FilterCriteria>(x=>({key:"id",doc:{key:"$eq",doc:x}}));

                        if(u.length)m.OrionDataModel.read({criteria:ff.length===1?ff[0]:{key:"$or",doc:ff}}).then(da=>{
                            u.forEach(a=>Pipeline[a[0]]=null);
                            da.data.forEach(da=>{
                                const t = da.data;
                                if(!t){logger.error("data pipeline not found and data not transformed");return;}
                                const a = GetConfigMap(t);
                                const y={
                                    match:a,
                                    model: da.modelName,
                                    context:da.context||[]
                                }
                                Pipeline[da.id]=y;
                            })
                        });
                    }
                    local.log("Context Broker Module received, arg",args)
                }catch(ex){

                }
            })
    
            if(MemoryCache.instance)return Res();
            new MemoryCache(this.config.REDIS_HOST,this.config.REDIS_DB||DEFAULT_REDIS_DATABASE).connect().then(()=>{
                logger.debug("memory cache connected");
                Res();
            });
        })
    }    
    static create<S extends string,U extends ProtectResponse<S>> (app: WebApp<S,U>, config: Partial<CONFIG>, brokers?:KeyValuePair<DATA_SINK>){

        return new DataConnectModule(app,
            Object.assign<CONFIG,Partial<CONFIG>>({ORION_ROOT:process.env.ORION_HOST||"", REDIS_HOST:process.env.REDIS_HOST||"", REDIS_DB:null } , config)
            ,brokers
        );
    }
}

export function seed(broadcast:Broadcast=(()=>{ })){
    initiate(broadcast);
}