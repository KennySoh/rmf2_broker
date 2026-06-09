"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.YamlModel = exports.Pipeline = void 0;
exports.getSink = getSink;
exports.getPipeline = getPipeline;
exports.getBroker = getBroker;
exports.seed = seed;
const webappmodule_1 = require("@rmf/webappmodule");
const route_1 = __importDefault(require("./routes/route"));
const entities_1 = require("./entities");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const logger = (0, sharedlibrary_1.getLog)();
const local = (0, sharedlibrary_1.getLog)("local");
const schema = process.argv.filter(s => s.startsWith("-sch=")).map(x => x.substring(5))[0] || process.env.SCHEMA || "SYSTEM";
const DEFAULT_REDIS_DATABASE = 15;
exports.Pipeline = {};
const typePipe = {};
const sinks = {};
var entities_2 = require("./entities");
Object.defineProperty(exports, "YamlModel", { enumerable: true, get: function () { return entities_2.YamlModel; } });
function getSink() { return sinks; }
function getPipeline(pipeline) {
    return new Promise((res, rej) => {
        if (exports.Pipeline[pipeline] || exports.Pipeline[pipeline] === null)
            return res(exports.Pipeline[pipeline]);
        entities_1.OrionDataModel.instance.read({ criteria: { key: "id", doc: { key: "$eq", doc: pipeline } } }).then(da => {
            const m = da.data[0];
            const t = m === null || m === void 0 ? void 0 : m.data;
            if (!t) {
                logger.error("data pipeline not found and data not transformed " + pipeline);
                return res(null);
            }
            const a = (0, webappmodule_1.GetConfigMap)(t);
            const y = {
                match: a,
                model: m.modelName,
                context: m.context || [],
                path: m.servicePath || "/"
            };
            exports.Pipeline[pipeline] = y;
            res(y);
        }).catch(() => {
            rej(null);
        });
    });
}
function getBroker(uu, type) {
    return new Promise(res => {
        type = type.filter(x => !typePipe[x] || typePipe[x] === null);
        if (type.length === 0)
            return res(typePipe);
        const cr = type.map(x => ({ key: "id", doc: { key: "$eq", doc: x } }));
        (0, entities_1.getModel)().TypePipeline.read({ criteria: cr.length === 1 ? cr[0] : { key: "$or", doc: cr } }).then(a => {
            logger.debug(uu, a);
            a.data.forEach(a => {
                typePipe[a.id] = { sink: a.sink };
            });
            res(typePipe);
        }).catch(ex => {
            res(typePipe);
            logger.error(ex);
        });
    });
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
class DataConnectModule extends webappmodule_1.WebModule {
    shutdown() {
        return webappmodule_1.MemoryCache.instance.close();
    }
    get name() { return "orion"; }
    constructor(app, config, sink) {
        super(app, config);
        this.broadcast = (type, id, data, timestamp, topic) => app.sendEvent(type, id, data, timestamp, topic);
        (0, entities_1.initiate)(this.broadcast);
        Object.assign(sinks, sink || {}, {
            "ngsi-v2": { rootUrl: `http://${process.env.HOST_NGSI_V2}:${process.env.PORT_NGSI_V2}`, type: "v2", context: [] },
            "ngsi-ld": { rootUrl: `http://${process.env.HOST_NGSI_LD}:${process.env.PORT_NGSI_LD}`, type: "ld", context: [] },
            "system_event": { type: "mq", publisher: sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT_NAME, topic: null },
            "logger": { rootUrl: `http://${process.env.HOST_LOGGER}:${process.env.PORT_LOGGER}`, type: "keyvalue", context: [] },
        });
    }
    dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
        if (type === sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT_NAME && topic === sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE) {
            webappmodule_1.StreamingEvent.emit(sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE, JSON.stringify({ type, id, data, timeStamp, topic, host }));
        }
    }
    setupSystemDatabase(conn) {
        return new Promise((res1, rej) => {
            res1();
        });
    }
    setupWebRoute(app, protect) {
        return new Promise((res, rej) => {
            //const root = Array.isArray(this.config.ORION_ROOT)?this.config.ORION_ROOT:[this.config.ORION_ROOT]
            //createRoute(app,this.SendEvent,"/orion","Orion Context Broker",root).then(res).catch(rej);
            entities_1.EventDataModel.instance.read({}).then(d => {
                const t = d.data.reduce((x, y) => {
                    x[y.id] = (0, webappmodule_1.GetConfigMap)(y.data);
                    return x;
                }, {});
                new route_1.default(app, sinks, undefined, t, sinks, this.broadcast);
                res();
            }).catch(rej);
        });
    }
    _setup() {
        const m = (0, entities_1.getModel)();
        return new Promise(Res => {
            logger.log("RECEIVING EVENT OrionBroker");
            webappmodule_1.StreamingEvent.addListener(sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE, (args) => {
                try {
                    const cfg = JSON.parse(args);
                    if (m.TypePipeline.eventId === cfg.id) {
                        const yf = Object.entries(cfg.data.data);
                        yf.filter(x => x[1] === "delete").forEach(x => typePipe[x[0]] = null);
                        const u = yf.filter(x => x[1] !== "delete").map(f => f[0]);
                        const ff = u.map(x => ({ key: "id", doc: { key: "$eq", doc: x } }));
                        if (u.length)
                            m.TypePipeline.read({ criteria: ff.length === 1 ? ff[0] : { key: "$or", doc: ff } }).then(da => {
                                u.forEach(a => typePipe[a[0]] = null);
                                da.data.forEach(a => {
                                    typePipe[a.id] = { sink: a.sink };
                                });
                            });
                    }
                    if (cfg.id === m.OrionDataModel.eventId) {
                        const yf = Object.entries(cfg.data.data);
                        yf.filter(x => x[1] === "delete").forEach(x => typePipe[x[0]] = null);
                        const u = yf.filter(x => x[1] !== "delete").map(f => f[0]);
                        const ff = u.map(x => ({ key: "id", doc: { key: "$eq", doc: x } }));
                        if (u.length)
                            m.OrionDataModel.read({ criteria: ff.length === 1 ? ff[0] : { key: "$or", doc: ff } }).then(da => {
                                u.forEach(a => exports.Pipeline[a[0]] = null);
                                da.data.forEach(da => {
                                    const t = da.data;
                                    if (!t) {
                                        logger.error("data pipeline not found and data not transformed");
                                        return;
                                    }
                                    const a = (0, webappmodule_1.GetConfigMap)(t);
                                    const y = {
                                        match: a,
                                        model: da.modelName,
                                        context: da.context || []
                                    };
                                    exports.Pipeline[da.id] = y;
                                });
                            });
                    }
                    local.log("Context Broker Module received, arg", args);
                }
                catch (ex) {
                }
            });
            if (webappmodule_1.MemoryCache.instance)
                return Res();
            new webappmodule_1.MemoryCache(this.config.REDIS_HOST, this.config.REDIS_DB || DEFAULT_REDIS_DATABASE).connect().then(() => {
                logger.debug("memory cache connected");
                Res();
            });
        });
    }
    static create(app, config, brokers) {
        return new DataConnectModule(app, Object.assign({ ORION_ROOT: process.env.ORION_HOST || "", REDIS_HOST: process.env.REDIS_HOST || "", REDIS_DB: null }, config), brokers);
    }
}
exports.default = DataConnectModule;
function seed(broadcast = (() => { })) {
    (0, entities_1.initiate)(broadcast);
}
