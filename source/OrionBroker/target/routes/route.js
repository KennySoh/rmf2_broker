"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const entities_1 = require("../entities");
const OrionUtility_1 = require("../OrionUtility");
const js_yaml_1 = __importDefault(require("js-yaml"));
const __1 = require("..");
const webappmodule_1 = require("@rmf/webappmodule");
const utility_1 = require("../OrionUtility/utility");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const webappmodule_2 = require("@rmf/webappmodule");
const logger = (0, sharedlibrary_1.getLog)();
const local = (0, sharedlibrary_1.getLog)("local");
//const yr - out?:KeyValuePair<SimpleObject|ComplexObject|QueryParameterExt<any>| QueryParameter<any>|"del">
const resp = [
    { code: 200, "header": "text/yaml", content: `Connection:
  description: This entity represents a database connection.
  properties:
    connection_id:
      description: Primary key for the connection.
      type: integer
` }
];
const yamlModelConfig = {
    id: { ret: resp, query: [{ name: "sys", type: "boolean" }, { name: "yaml", type: "boolean" }], callback(data, req) {
            if (req.query.yaml) {
                return Promise.resolve(data === null || data === void 0 ? void 0 : data.fileData);
            }
            return Promise.resolve(data);
        } },
    query: { query: [{ name: "sys", type: "boolean" }], callback: (data) => {
            return Promise.resolve(data === null || data === void 0 ? void 0 : data.map(x => { x.fileData = x.fileData ? "<< file >>" : null; return x; }));
        } },
    insert: { pre: (entity) => {
            const d = new Date();
            return new Promise((res, rej) => {
                try {
                    const uuid = js_yaml_1.default.load(entity.filename.data.toString("utf-8"));
                }
                catch (ex) {
                    rej(ex);
                }
                res({
                    id: entity.id, description: entity.description || "", filename: entity.filename.filename, fileData: entity.filename.data.toString("utf-8"),
                    CreatedBy: "system", CreateTime: d, UpdatedBy: "system", UpdateTime: d
                });
            });
        }, sync: (0, sharedlibrary_1.standard_sync)([], { fileData: "del", filename: { name: "filename", type: "file", required: true } }) },
    update: { pre: (entity) => {
            const d = new Date();
            return new Promise((res, rej) => {
                try {
                    js_yaml_1.default.load(entity.filename.data.toString("utf-8"));
                }
                catch (ex) {
                    rej(ex);
                }
                res({
                    id: entity.id, description: entity.description || "", filename: entity.filename.filename, fileData: entity.filename.data.toString("utf-8")
                });
            });
        }, sync: (0, sharedlibrary_1.standard_sync)([], { fileData: "del", filename: { name: "filename", type: "file", required: true } }) }
};
const OY = "Data Transformation Pipeline";
function orionDataModelConfig(broadcast) {
    function pro(entity) {
        const y = Object.assign({
            type: {
                type: "string", info: "='rmf:generic:type'", typeName: "string"
            },
            id: {
                type: "string", info: "=sys.UUID", typeName: "string"
            }
        }, entity.modelName ? {} : (entity === null || entity === void 0 ? void 0 : entity.data) || {});
        const u = entity.modelName ? (0, OrionUtility_1.getDataModel)(entity.modelName, true, broadcast) : Promise.resolve(entity.data || {});
        return new Promise((res, rej) => {
            u.then(x => {
                entity.data = Object.assign(x, y);
                res(entity);
            }).catch(rej);
        });
    }
    ;
    return {
        tag: OY,
        query: {
            query: [{ name: "sys", type: "boolean" }],
            callback: (data) => {
                return Promise.resolve(data === null ? null : data.map(x => { x.data = x.data ? { key: "value" } : null; return x; }));
            }
        },
        id: { query: [{ name: "sys", type: "boolean" }] },
        update: { pre: pro },
        insert: { pre: pro }
    };
}
//test
//expecting LD 
function sendv2proxy(data, pipeline, context, pth, broadcast, sinks, type) {
    console.log("......context 1....", context);
    const CONTEXT = (context || []).reduce((p, c) => {
        p[c] = true;
        return p;
    }, {});
    const ngsi = {
        raw: type === "raw" ? data : null, v2: null, ld: type === "ld" ? data : null
    };
    const name = (typeof pipeline === "string" ? pipeline : pipeline === null || pipeline === void 0 ? void 0 : pipeline.model) || "rmf_generic_loggers";
    const [id_dict, type_dict] = data.reduce((p, c) => {
        if (c.type.startsWith("@"))
            return p;
        p[0][c.id] = c.type;
        const u = p[1][c.type] || [];
        u.push(c.id);
        p[1][c.type] = u;
        return p;
    }, [{}, {}]);
    const time = new Date();
    if (Object.keys(id_dict).length)
        broadcast("@DATA_CHANGE", `${time.getTime()}`, id_dict, time, null);
    const final = {};
    return new Promise(rr => {
        const uu = new Date().getTime();
        (0, __1.getBroker)(uu, Object.keys(type_dict)).then((tc) => {
            data.forEach(a => {
                var _a;
                const _sink = ((_a = tc[a.type]) === null || _a === void 0 ? void 0 : _a.sink) || [];
                _sink.forEach(s => {
                    const asink = sinks[s];
                    if (asink.type === "event") {
                        const d = ngsi.raw || (ngsi.ld || []).map(k => {
                            return (0, utility_1.ld2raw)(k);
                        });
                        ngsi.raw = d;
                        final["mq"] = { url: asink.publisher, mode: "mq", context: CONTEXT, event: asink.topic, data: ngsi.raw };
                    }
                    else {
                        const key = asink.type + "\t" + asink.rootUrl;
                        const u = final[key] || { url: asink.rootUrl, mode: asink.type, context: {}, data: [] };
                        u.context = (asink.context || []).reduce((p, c) => {
                            p[c] = true;
                            return p;
                        }, Object.assign(u.context, CONTEXT));
                        if (asink.type === "keyvalue") {
                            const d = ngsi.raw || (ngsi.ld || []).map(k => {
                                return (0, utility_1.ld2raw)(k);
                            });
                            ngsi.raw = d;
                            u.data.push(...ngsi.raw);
                        }
                        if (asink.type === "ld") {
                            const us = ngsi.ld || (ngsi.raw || []).map(k => {
                                return Object.entries(k).reduce((pp, c) => {
                                    if (c[0] === "id" || c[0] === "type")
                                        return pp;
                                    pp[c[0]] = (0, webappmodule_1.getLD)(c[1], undefined);
                                    return pp;
                                }, { id: k.id, type: k.type });
                            });
                            ngsi.ld = us;
                            u.data.push(...us);
                        }
                        if (asink.type === "v2") {
                            const us1 = ngsi.v2 || ((ngsi.ld ? ngsi.ld.map(k => (0, utility_1.ld2v2)(k)) : (ngsi.raw ? ngsi.raw.map(k => {
                                return Object.entries(k).reduce((x, y) => {
                                    if (y[0] === "id" || y[0] === "type") {
                                        x[y[0]] = y[1];
                                    }
                                    else {
                                        x[y[0]] = (0, webappmodule_1.getV2)(y[1], undefined);
                                    }
                                    return x;
                                }, {});
                            }) : [])));
                            ngsi.v2 = us1;
                            u.data.push(...ngsi.v2);
                        }
                        final[key] = u;
                    }
                });
            });
            const m = Object.values(final).map(x => new Promise(res => {
                const tim = new Date();
                const headers = new Headers();
                headers.append("content-type", "application/json"); //,x.path?.length?{"Fiware=ServicePath":x.path}:{})
                function _f(url, a) {
                    return fetch(url, a);
                }
                switch (x.mode) {
                    case "mq":
                        x.context;
                        broadcast(x.url, (pth === null || pth === void 0 ? void 0 : pth.length) ? pth : `@EVENT_BROADCAST-${tim.getTime()}`, x.data, tim, x.event);
                        return res();
                    case "v2":
                        if ((pth === null || pth === void 0 ? void 0 : pth.length) > 1)
                            headers.append("Fiware-ServicePath", pth);
                        logger.debug("sending to ", x.url);
                        return _f(`${x.url}/v2/op/update`, {
                            method: "post", body: JSON.stringify({ actionType: "append", entities: x.data }), headers
                        }).then((e) => {
                            e.text().then(t => {
                                logger.debug("V2-------\n", t);
                                res();
                            });
                        }).catch(Ex => {
                            logger.error(Ex);
                            res();
                        });
                    case "keyvalue":
                        if ((pth === null || pth === void 0 ? void 0 : pth.length) > 1)
                            headers.append("Fiware-ServicePath", pth);
                        logger.debug("sending to ", `${x.url}/logger/insert/${encodeURIComponent(name)}`);
                        return _f(`${x.url}/logger/insert/${encodeURIComponent(name)}`, {
                            method: "post", body: JSON.stringify(x), headers
                        }).then(() => {
                            res();
                        }).catch(e => {
                            console.error(e);
                            res();
                        });
                    case "ld":
                        if ((pth === null || pth === void 0 ? void 0 : pth.length) > 1)
                            headers.append("Fiware-ServicePath", pth);
                        const ct = (Object.keys(x.context)[0]) || `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/${encodeURIComponent(name)}/context.jsonld`;
                        headers.append("Link", `<${ct}>; rel="http://www.w3.org/ns/json-ld#context"; type="application/ld+json"`);
                        headers.append("Accept", "application/ld+json");
                        ///:model/context.jsonld
                        logger.debug("sending", x);
                        return _f(`${x.url}/ngsi-ld/v1/entityOperations/upsert`, {
                            method: "post", body: JSON.stringify(x.data), headers
                        }).then((e) => {
                            e.text().then(t => {
                                logger.error(ct);
                                logger.error(t);
                                res();
                            }).catch(Ex => {
                                logger.error(Ex);
                                res();
                            });
                        }).catch(Ex => {
                            logger.error(Ex);
                            res();
                        });
                }
            }));
            m.length === 0 ? Promise.all(m).finally(rr) : rr();
        });
    });
}
class ConnectionRoute extends sharedlibrary_1.WebController {
    id() {
        return "Context Broker Adapter";
    }
    constructor(app, brokers, protect, events, sinks, broadcast) {
        super(app, "/context");
        this.eventPipeline = {};
        this.brokers = brokers;
        this.broadcast = broadcast || (() => { });
        (0, entities_1.initiate)(this.broadcast);
        this.sinks = sinks || {};
        this.eventPipeline = events || {};
        (0, drivers_1.tableCurdRoute)(this, entities_1.YamlModel.instance, "model", yamlModelConfig);
        (0, drivers_1.tableCurdRoute)(this, entities_1.OrionDataModel.instance, "config", orionDataModelConfig(this.broadcast));
        (0, drivers_1.tableCurdRoute)(this, entities_1.EventDataModel.instance, "eventModel");
        (0, drivers_1.tableCurdRoute)(this, entities_1.TypePipeline.instance, "action");
        webappmodule_1.StreamingEvent.on("@EVENT_PIPELINE@", (data) => {
            data.forEach(x => {
                this.eventPipeline[x[0]] = (0, webappmodule_2.GetConfigMap)(x[1]);
            });
        });
    }
    postDbLink(meta) {
        return new Promise((res, rej) => {
            if (!meta.body)
                return rej({ code: 500, message: "invalid argument" });
            const body = meta.body;
            (0, __1.getPipeline)(body.pipeline).then(pipe => {
                if (!pipe)
                    return rej({ code: 500, message: "pipeline not found" });
                const d = body.data || [];
                const o = d.map(x => (0, webappmodule_1.UpdateModel)(pipe.match, x, "ld", true));
                const yx = Array.isArray(pipe.context) ? pipe.context : [];
                const ct = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/${encodeURIComponent(pipe.model)}/context.jsonld`;
                const all = Object.keys([ct, ...body.context || [], ...yx || []].reduce((p, c) => { p[c] = true; return p; }, {}));
                sendv2proxy(o, pipe, all, body.servicePath || "", this.broadcast, this.sinks || {}, "ld").finally(() => {
                    res();
                });
            }).catch(rej);
        });
    }
    postEvent(meta) {
        var _a;
        logger.debug("EVENT================", (_a = meta.body) === null || _a === void 0 ? void 0 : _a.data.map(x => ({ type: x.type, id: x.id })));
        if (!meta.body)
            return Promise.reject({ code: 500, message: "invalid argument" });
        const body = meta.body;
        const ignored = body.data.filter(x => !x.type || x.type.startsWith("@"));
        if (ignored.length) {
            logger.warn("ignoring following model", ignored.map(i => JSON.stringify(i)).join("\n"));
        }
        if (ignored.length === body.data.length && body.data.length !== 0) {
            return Promise.resolve();
        }
        const p = body.data;
        const a = p.reduce((p, x) => {
            if (!x.id)
                x.id = "urn:" + webappmodule_1.FuncParam.inst.UUID;
            if (!x.type)
                x.type = "@GenericEvent";
            const arr = p[x.type] || [];
            arr.push(x);
            p[x.type] = arr;
            return p;
        }, {});
        const m = Object.entries(a);
        const n = m.filter(x => !this.eventPipeline[x[0]]);
        return (0, sharedlibrary_1.sequential)(...(n.length ? [() => new Promise(r => {
                const q = n.map(x => {
                    const a = x[1].length > 5 ? x[1].slice(0, 5) : x[1];
                    const q = [x[0], Object.assign(a[0], ...a.slice(1))];
                    const y = Object.entries(q[1]).reduce((p, c) => {
                        let type = typeof c[1];
                        switch (type) {
                            case "function":
                            case "symbol":
                            case "undefined": return p;
                            case "bigint":
                                p[c[0]] = { type: "number", info: `[${c[0]}]` };
                                break;
                            case "object": {
                                if (Array.isArray(c[1])) {
                                    if (c[1].length === 0)
                                        return p;
                                    const y = (0, sharedlibrary_1.fixType2)(typeof c[1][0]) || "string";
                                    if (y === "array")
                                        return p;
                                    if (y === "object") {
                                        p[c[0]] = { type: "array", subtype: "object", info: `=data[\"${c[0]}\"]`, typeName: "" };
                                        break;
                                    }
                                    else {
                                        p[c[0]] = { type: "array", subtype: y, info: '=data[\"${c[0]}\"]', typeName: "" };
                                        break;
                                    }
                                }
                                else {
                                    p[c[0]] = { type: "object", info: "=data[\"${c[0]}\"]" };
                                    return p;
                                }
                            }
                            default: p[c[0]] = { type: type, info: `[${c[0]}]` };
                        }
                        return p;
                    }, {});
                    return [q[0], y];
                });
                entities_1.EventDataModel.instance.insert(...q.map(x => ({
                    id: x[0], description: "", data: x[1]
                }))).then(() => {
                    q.forEach(e => {
                        this.eventPipeline[e[0]] = true;
                    });
                    webappmodule_1.StreamingEvent.emit("@EVENT_PIPELINE@", q);
                    r();
                }).catch(() => {
                    r();
                });
            })] : []), ...m.map((c) => () => new Promise(rr => {
            var _a;
            console.log("sending", c, Object.keys(this.eventPipeline));
            const ct = Object.keys([...((_a = meta.body) === null || _a === void 0 ? void 0 : _a.context) || [], `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/${encodeURIComponent(c[0])}/context.jsonld`].reduce((p, c) => {
                p[c] = true;
                return p;
            }, {}));
            if (this.eventPipeline[c[0]]) {
                const evt = this.eventPipeline[c[0]];
                if (evt === true) {
                    logger.warn("pending event set up, the message will pass thr here");
                    return sendv2proxy(c[1], c[0], ct, body.servicePath || "/", this.broadcast, this.sinks, "raw").finally(rr);
                }
                const up = c[1].map(k => {
                    try {
                        const u = (0, webappmodule_1.UpdateModel)(evt, k, "raw");
                        return u;
                    }
                    catch (ex) {
                        console.error(ex);
                        rr();
                    }
                });
                console.log("MAPPING", JSON.stringify(up));
                return sendv2proxy(up, c[0], ct, body.servicePath || "/", this.broadcast, this.sinks, "raw").finally(rr);
            }
            sendv2proxy(c[1], c[0], ct, body.servicePath || "/", this.broadcast, this.sinks, "raw").finally(rr);
        })));
    }
    getSinks() {
        return this.brokers;
    }
}
exports.default = ConnectionRoute;
__decorate([
    (0, sharedlibrary_1.body)({ mode: "", name: "DB Data Link", type: "object", subType: {
            pipeline: { mode: "", name: "", type: "string" },
            data: { mode: "", name: "", type: "array", subType: {} },
            context: { mode: "", name: "", type: "strarray", subType: "string" },
            servicePath: { mode: "", name: "", type: "string" }
        } }),
    (0, sharedlibrary_1.endPoint)("post", "/pipedb"),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "postDbLink", null);
__decorate([
    (0, sharedlibrary_1.body)({ mode: "", name: undefined, type: "object", subType: {
            data: { mode: "", name: "", type: "array", subType: {}, required: true },
            servicePath: { mode: "", name: "", type: "string" },
            context: { mode: "", name: "", type: "strarray", subType: "string" }
        } }),
    (0, sharedlibrary_1.endPoint)("post", "/event"),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "postEvent", null);
__decorate([
    (0, sharedlibrary_1.response)("200", { mode: "anyOf", name: "ResponseObject", type: [
            { name: "", type: "object", subType: {
                    type: { type: "string", enum: ["event"], name: "" },
                    eventName: { type: "string", name: "" },
                }, mode: undefined },
            { name: "", type: "object", subType: {
                    type: { type: "string", enum: ["ld", "v2", "keyvalue"], name: "" },
                    rootUrl: { type: "string", name: "" },
                    context: { type: "strarray", name: "", subType: "string" },
                    servicePath: { type: "string", name: "" },
                }, mode: undefined },
        ] }, "Data action broker"),
    (0, sharedlibrary_1.endPoint)("get", "/sink"),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "getSinks", null);
