import express from "express"
import { getModel, OrionDataModel, YamlModel, iOrionDataModel, iOrionYamlModel, iTypePipeline, initiate, TypePipeline, EventDataModel } from "../entities";
import {  getDataModel } from "../OrionUtility";
import yaml from "js-yaml"
import { DATA_SINK, getBroker, getPipeline, PIPELINE } from "..";
import { getLD,  getV2, UpdateModel, FuncParam, TableRoute, StreamingEvent} from "@rmf/webappmodule";

import { ld2raw, ld2v2 } from "../OrionUtility/utility";
import { getLog, RESPONSE, WebEndPoint, FILE_TYPE, standard_sync, Broadcast, NGSI_LD_INTERFACE, NGSI_V2_INTERFACE, NATIVE_OBJECT, NATIVE_ELEMENT_TYPE, ProtectResponse, WebController, Protection, body, endPoint, response, sequential, fixType2, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { _MATCHING, _MATCHING_O, FUNC } from "@rmf/webappmodule/source/defiition";
import {tableCurdRoute} from "@rmf/drivers"
import { CURD_CALLBACK } from "@rmf/drivers/source/database/webController";
import {  GetConfigMap } from "@rmf/webappmodule"

const logger = getLog();
const local  = getLog("local")

//const yr - out?:KeyValuePair<SimpleObject|ComplexObject|QueryParameterExt<any>| QueryParameter<any>|"del">

const resp:RESPONSE[] =  [
    {code:200,"header":"text/yaml", content:
`Connection:
  description: This entity represents a database connection.
  properties:
    connection_id:
      description: Primary key for the connection.
      type: integer
`}
];

const yamlModelConfig:CURD_CALLBACK<iOrionYamlModel,any,any> = {
    id:{ret:resp, query:[{name:"sys",type:"boolean"},{name:"yaml",type:"boolean"}],callback(data:iOrionYamlModel|null, req:WebEndPoint<{},{},{yaml:boolean}>) {
        if(req.query.yaml){
            return Promise.resolve(data?.fileData)
        }
        return Promise.resolve(data);
    }},
    query:{query:[{name:"sys",type:"boolean"}],callback:(data:iOrionYamlModel[]|null)=>{
        return Promise.resolve(data?.map(x=>{x.fileData=x.fileData?"<< file >>": null; return x}));
    }},
    insert:  {pre:(entity:{id:string, filename: FILE_TYPE, description?:string})=>{
        const d=new Date();
        return new Promise<iOrionYamlModel|null>((res,rej)=>{
            try{
                const uuid = yaml.load(entity.filename.data.toString("utf-8")) as {properties?:{type?:any,id?:any}};
            }catch(ex){
                rej(ex);
            }
            res( {
                id:entity.id, description: entity.description||"", filename:entity.filename.filename, fileData :entity.filename.data.toString("utf-8"),
                CreatedBy:"system", CreateTime:d, UpdatedBy:"system",UpdateTime:d
            });
        });
    },sync: standard_sync([],{fileData:"del",filename:{name:"filename",type:"file",required:true}})},
    update:  {pre:(entity:{id:string, filename: FILE_TYPE, description?:string})=>{
        const d=new Date();
        return new Promise<Partial<iOrionYamlModel>>((res,rej)=>{
            try{
                yaml.load(entity.filename.data.toString("utf-8"));
            }catch(ex){
                rej(ex);
            }
            res( {
                id:entity.id, description: entity.description||"", filename:entity.filename.filename, fileData :entity.filename.data.toString("utf-8")
            });
        });
    }, sync: standard_sync([],{fileData:"del",filename:{name:"filename",type:"file",required:true}}) }
}
const OY="Data Transformation Pipeline"
function orionDataModelConfig(broadcast:Broadcast):CURD_CALLBACK<iOrionDataModel,any,any> {
    function pro (entity:iOrionDataModel){
        const y:KeyValuePair<_MATCHING> = Object.assign({
            type:{
                type:"string", info:"='rmf:generic:type'", typeName:"string"
            },
            id:{
                type:"string", info:"=sys.UUID", typeName:"string"
            }
        },
            entity.modelName ? {}: entity?.data||{});
        const u = entity.modelName?getDataModel(entity.modelName,true,broadcast):Promise.resolve(entity.data||{});
        return new Promise<iOrionDataModel>((res,rej)=>{
            u.then(x=>{
                entity.data = Object.assign(x,y);
                res(entity);
            }).catch(rej);
        })
    };
    return {
        tag:OY,
        query:{
            query:[{name:"sys",type:"boolean"}],
            callback:(data:iOrionDataModel[]|null)=>{
                return Promise.resolve(data===null?null:data.map(x=>{ x.data = x.data ? {key:"value"} : null;  return x;}));
            }
        },
        id:{query:[{name:"sys",type:"boolean"}]},
        update:{pre:pro},
        insert:{ pre:pro }
    }
}
//test
//expecting LD 
function sendv2proxy(data:({type:string,id:string} & any)[], pipeline:PIPELINE|string, context:string[], pth:string,broadcast:Broadcast, sinks: KeyValuePair<DATA_SINK>,type:"ld"|"raw"){
    console.log("......context 1....",context)
    const CONTEXT=(context||[]).reduce((p:KeyValuePair<boolean>,c)=>{
        p[c]=true;return p;
    },{});
    const ngsi:  {ld:NGSI_LD_INTERFACE[]|null} & {v2:NGSI_V2_INTERFACE[]|null} & {raw:({id:string,type:string} & NATIVE_OBJECT)[]|null}  = {
        raw:type==="raw"?data:null,v2:null,ld:type==="ld"?data:null
    };
    const name = (typeof pipeline==="string"?pipeline:pipeline?.model)||"rmf_generic_loggers"
    const [id_dict, type_dict] = data.reduce((p:[KeyValuePair<string>,KeyValuePair<string[]>],c:{id:string,type:string})=>{
        if(c.type.startsWith("@"))return p;
        p[0][c.id] = c.type;
        const u = p[1][c.type]||[];
        u.push(c.id);
        p[1][c.type]=u;
        return p;
    },[{},{}]);
    const time=new Date();
    if(Object.keys(id_dict).length)broadcast("@DATA_CHANGE",`${time.getTime()}`,id_dict,time,null);
    const final : KeyValuePair<
        {url:string,mode:"mq",context:KeyValuePair<boolean>,event:string[]|null, data:KeyValuePair<NATIVE_ELEMENT_TYPE>[]} |
        {url:string,mode:"keyvalue",context:KeyValuePair<boolean>, data:KeyValuePair<NATIVE_ELEMENT_TYPE>[]} | 
        {url:string,mode:"v2",context:KeyValuePair<boolean>, data:NGSI_V2_INTERFACE[]}  |
        {url:string,mode:"ld",context:KeyValuePair<boolean>, data:NGSI_LD_INTERFACE[]} 
    > = {};
    return new Promise<void>(rr=>{
        const uu=new Date().getTime();
        getBroker(uu,Object.keys(type_dict)).then((tc)=>{
            data.forEach(a=>{
                const _sink  = tc[a.type]?.sink||[];
                _sink.forEach(s=>{
                    const asink = sinks[s];
                    if(asink.type==="event"){
                        const d=ngsi.raw || (ngsi.ld||[]).map(k=>{
                            return ld2raw(k);
                        }) ;
                        ngsi.raw = d as any;
                        final["mq"] ={url:asink.publisher,mode:"mq",context:CONTEXT,event:asink.topic, data:ngsi.raw as any};
                    }else{
                        const key = asink.type + "\t"+ asink.rootUrl
                        const u = final[key]||{url:asink.rootUrl, mode:asink.type,context:{}, data:[]};
                        u.context = (asink.context||[]).reduce((p,c)=>{
                            p[c]=true;
                            return p;
                        },Object.assign(u.context,CONTEXT));
                        if(asink.type==="keyvalue"){
                            const d=ngsi.raw || (ngsi.ld||[]).map(k=>{
                                return ld2raw(k);
                            }) ;
                            ngsi.raw = d as any;
                            u.data.push(...ngsi.raw as any[]);
                        }
                        if(asink.type==="ld"){
                            const us = ngsi.ld || (ngsi.raw||[]).map(k=>{
                                return Object.entries(k).reduce((pp:NGSI_LD_INTERFACE,c)=>{
                                    if(c[0]==="id" || c[0]==="type")return pp;
                                    pp[c[0]]=getLD(c[1],undefined);
                                    return pp;
                                },{id:k.id ,type:k.type} as NGSI_LD_INTERFACE);
                            });
                            ngsi.ld=us;
                            u.data.push(...us as any[])
                        }
                        if(asink.type==="v2"){
                            const us1= ngsi.v2 || ( (ngsi.ld ? ngsi.ld.map(k=>ld2v2(k)) : (ngsi.raw ? ngsi.raw.map(k=>{
                                return Object.entries(k).reduce((x:any,y)=>{
                                    if(y[0]==="id" || y[0]==="type"){
                                        x[y[0]]=y[1];
                                    }else{
                                        x[y[0]]=getV2(y[1],undefined);
                                    }
                                    return x;
                                },{})
                            }):[])));
                           
                            ngsi.v2 =us1;
                            u.data.push(...ngsi.v2 as any[])
                        }
        
                        final[key] = u;
                    }
                })
            });
            const m = Object.values(final).map(x=>new Promise<void>(res=>{
                const tim=new Date();
                const headers=new Headers();
                headers.append("content-type","application/json");//,x.path?.length?{"Fiware=ServicePath":x.path}:{})
                function _f(url:string,a:any){
                    return fetch(url,a);
                }
                
                switch(x.mode){
                    case "mq":
                        x.context
                        broadcast(x.url,pth?.length?pth:`@EVENT_BROADCAST-${tim.getTime()}`,x.data,tim,x.event);
                        return res();
                    case "v2":
                        if(pth?.length>1)headers.append("Fiware-ServicePath",pth);
                        
                        logger.debug("sending to ",x.url);
                        
                        return _f(`${x.url}/v2/op/update`,{
                            method:"post",body:JSON.stringify({actionType:"append",entities:  x.data}), headers
                        }).then((e)=>{
                            
                            e.text().then(t=>{
                                logger.debug("V2-------\n",t);
                                res();
                            });
                        }).catch(Ex=>{
                            logger.error(Ex);
                            res();
                        })
                    case "keyvalue":
                        if(pth?.length>1)headers.append("Fiware-ServicePath",pth);    
                        
                        logger.debug("sending to ",`${x.url}/logger/insert/${encodeURIComponent(name)}`);
                        return _f(`${x.url}/logger/insert/${encodeURIComponent(name)}`,{
                            method:"post",body:JSON.stringify(x), headers
                        }).then(()=>{
                            res();
                        }).catch(e=>{
                            console.error(e);
                            res();
                        });
                    case "ld":
                        if(pth?.length>1)headers.append("Fiware-ServicePath",pth);    
                        const ct = (Object.keys(x.context)[0])||`http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/${encodeURIComponent(name)}/context.jsonld`;
                        headers.append("Link",`<${ct}>; rel="http://www.w3.org/ns/json-ld#context"; type="application/ld+json"` );
                        headers.append("Accept","application/ld+json");
                        ///:model/context.jsonld
                        logger.debug("sending", x);
                        return _f(`${x.url}/ngsi-ld/v1/entityOperations/upsert`,{
                            method:"post",body:JSON.stringify(x.data), headers
                        }).then((e)=>{
                        
                            e.text().then(t=>{
                                logger.error(ct);
                                logger.error(t);
                                res();
                            }).catch(Ex=>{
                                logger.error(Ex);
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
    })
}

export default class ConnectionRoute<U extends string, T extends ProtectResponse<U>> extends WebController<U,T> {
    broadcast:Broadcast
    brokers:KeyValuePair<DATA_SINK>
    sinks: KeyValuePair<DATA_SINK>
    eventPipeline:KeyValuePair<KeyValuePair<_MATCHING_O>|true> = {};
    id(): string {
        return "Context Broker Adapter"
    }
    
    constructor(app: express.Router, brokers:KeyValuePair<DATA_SINK>, protect?:KeyValuePair<Protection<U,T>>, events?: KeyValuePair<KeyValuePair<_MATCHING_O>>,  sinks?:KeyValuePair<DATA_SINK>,broadcast?:Broadcast){
        super(app,"/context")
        this.brokers = brokers;
        this.broadcast=broadcast||(()=>{ });
        initiate(this.broadcast);
        this.sinks = sinks||{};
        this.eventPipeline = events || {};
        
        tableCurdRoute(this,YamlModel.instance,"model",yamlModelConfig);
        tableCurdRoute(this,OrionDataModel.instance,"config",orionDataModelConfig(this.broadcast));
        
        tableCurdRoute(this,EventDataModel.instance,"eventModel");
        tableCurdRoute(this,TypePipeline.instance,"action");

        StreamingEvent.on("@EVENT_PIPELINE@",(data:[string,KeyValuePair<_MATCHING>][])=>{
            data.forEach(x=>{
                this.eventPipeline[x[0]]=GetConfigMap(x[1]);
            })
        })
    }
    
    @body({mode:"",name:"DB Data Link",type:"object",subType:{
        pipeline:{mode:"",name:"", type:"string"},
        data:{mode:"",name:"", type:"array",subType:{}},
        context:{mode:"",name:"", type:"strarray",subType:"string"},
        servicePath:{mode:"",name:"", type:"string"}
    }})
    @endPoint("post","/pipedb")
    postDbLink(meta:WebEndPoint<{},{},{},{pipeline:string,data:any,context:string[],servicePath:string}>){
        return new Promise<void>((res,rej)=>{
            if(!meta.body)return rej({code:500,message:"invalid argument"})
            const body=meta.body
            getPipeline(body.pipeline).then(pipe=>{
                if(!pipe)return rej({code:500,message:"pipeline not found"})
                    
                const d:any[] = body.data||[];
                const o = d.map(x=>UpdateModel(pipe.match,x,"ld",true)) as any[];
                const yx = Array.isArray(pipe.context)?pipe.context:[];
                const ct = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/${encodeURIComponent(pipe.model)}/context.jsonld`;
                const all = Object.keys([ct,...body.context||[],...yx||[]].reduce((p:KeyValuePair<boolean>,c)=>{p[c]=true;return p;},{}));
                sendv2proxy(o,pipe,all,body.servicePath||"",this.broadcast,this.sinks||{},"ld").finally(()=>{
                    res();
                })
            }).catch(rej)
        }) 
    }
    @body({mode:"",name:undefined,type:"object",subType:{
        data:{mode:"",name:"", type:"array",subType:{}, required:true},
        servicePath:{mode:"",name:"", type:"string"},
        context:{mode:"",name:"", type:"strarray",subType:"string"}
    }})
    @endPoint("post","/event")
    postEvent(meta:WebEndPoint<{},{},{},{data:any[],servicePath?:string,context?:string[]}>){
        logger.debug("EVENT================",meta.body?.data.map(x=>({type:x.type,id:x.id})));
        if(!meta.body)return Promise.reject({code:500,message:"invalid argument"});
        const body:{servicePath?:string, data:{type?:string}[]}  = meta.body;
        const ignored = body.data.filter(x=>!x.type || x.type.startsWith("@"));
        if(ignored.length){
            logger.warn("ignoring following model",ignored.map(i=>JSON.stringify(i)).join("\n"));
        }
        if(ignored.length===body.data.length && body.data.length!==0){
            return Promise.resolve();
        }
        const p=body.data as any[];
        const a = p.reduce((p:KeyValuePair<JSONArray>,x)=>{
            if(!x.id)x.id = "urn:"+FuncParam.inst.UUID;
            if(!x.type)x.type = "@GenericEvent";
            const arr = p[x.type]||[]
            arr.push(x);
            p[x.type] = arr;
            return p;
        },{})

        const m = Object.entries(a) as [string,KeyValuePair<JSONObject>[]][];
        const n = m.filter(x=>!this.eventPipeline[x[0]]);
        return sequential(...(n.length ? [()=>new Promise<void>(r=>{
            const q = n.map<[string, KeyValuePair<_MATCHING>]>(x=>{
                const a = x[1].length > 5 ? x[1].slice(0,5) : x[1];
                const q:[string,JSONObject] = [x[0],Object.assign(a[0],...a.slice(1))];
                const y = Object.entries(q[1]).reduce((p:KeyValuePair<_MATCHING>,c)=>{
                    let type = typeof c[1];
                    switch(type){
                        case "function":
                        case "symbol":
                          case "undefined":return p;
                        case "bigint": p[c[0]]={type:"number",info:`[${c[0]}]`};break;
                        case "object":{
                            if(Array.isArray(c[1]) ){
                                if(c[1].length===0)return p;
                                const y = fixType2(typeof c[1][0])||"string"
                                if(y==="array")return p;
                                if(y==="object"){
                                    p[c[0]]={type:"array",subtype:"object",info:`=data[\"${c[0]}\"]` as any, typeName:""} as any;break;
                                }else{
                                    p[c[0]]={type:"array",subtype:y,info:'=data[\"${c[0]}\"]', typeName:""};break;
                                }
                            }else{
                                p[c[0]]={type:"object",info:"=data[\"${c[0]}\"]"}
                                return p;
                            }
                        }
                        default: p[c[0]] = {type:type, info : `[${c[0]}]`}

                    }
                    return p;
                },{});
                return [q[0],y];

            });
            EventDataModel.instance.insert(...q.map(x=>({
                id:x[0] , description:"", data:x[1]} 
            ))).then(()=>{
                q.forEach(e=>{
                    this.eventPipeline[e[0]]=true;
                })
                StreamingEvent.emit("@EVENT_PIPELINE@",q);
                r();
            }).catch(()=>{
                r();
            })

        })]:[] ), ...m.map((c)=>()=>new Promise<void>(rr=>{
            console.log("sending",c, Object.keys(this.eventPipeline));
            const ct=Object.keys([...meta.body?.context||[],`http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/${encodeURIComponent(c[0])}/context.jsonld`].reduce((p:KeyValuePair<boolean>,c)=>{
                p[c]=true;return p;
            },{}));
            if(this.eventPipeline[c[0]]){
                const evt = this.eventPipeline[c[0]];
                if(evt===true){
                    logger.warn("pending event set up, the message will pass thr here");
                    return sendv2proxy(c[1],c[0],ct, body.servicePath||"/",this.broadcast,this.sinks,"raw").finally(rr);
                }
                const up = c[1].map(k=>{
                    try{
                        const u = UpdateModel(evt,k as any,"raw");
                        return u;
                    }catch(ex){
                        console.error(ex);
                        rr();
                    }
                });
                console.log("MAPPING",JSON.stringify(up));
                return sendv2proxy(up,c[0],ct, body.servicePath||"/",this.broadcast,this.sinks,"raw").finally(rr);
            }
            sendv2proxy(c[1],c[0],ct, body.servicePath||"/",this.broadcast,this.sinks,"raw").finally(rr);
        })));
    }
    @response("200", { mode:"anyOf",name:"ResponseObject", type:[
        {name:"", type:"object", subType:{
            type:{type:"string", enum:["event"],name:""},
            eventName:{type:"string",name:""},
        },mode:undefined},
        {name:"", type:"object", subType:{
            type:{type:"string", enum:["ld","v2","keyvalue"],name:""},
            rootUrl:{type:"string",name:""},
            context:{type:"strarray",name:"",subType:"string"},
            servicePath:{type:"string",name:""},
        },mode:undefined},
    ]  },"Data action broker")
    @endPoint("get","/sink")
    getSinks(){
        return this.brokers;
    }

 
}