"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.EventManagerModule = void 0;
exports.seed = seed;
const webAppModule_1 = require("@rmf/webAppModule");
const route_1 = __importDefault(require("./route"));
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const local = (0, sharedlibrary_1.getLog)("local");
const logger = (0, sharedlibrary_1.getLog)();
const SYS_CONFIG = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE;
class EventManagerModule extends webAppModule_1.WebModule {
    shutdown() {
        return Promise.resolve();
    }
    get name() { return "events"; }
    constructor(app, config, send, _sendToProxy) {
        super(app, config);
        this.buffer = [];
        this.isBusy = false;
        this.sendEvent = send || null;
        EventManagerModule.instance = this;
    }
    dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
        if (Buffer.isBuffer(data))
            return;
        if (type === sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT_NAME && topic === sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE) {
            webAppModule_1.StreamingEvent.emit(SYS_CONFIG, JSON.stringify({ type, id, data, timeStamp, topic, host }));
        }
        else {
            if (typeof data !== "object")
                return;
            if (Array.isArray(data) || data instanceof Date)
                return;
            if (this.isBusy || data === null) {
                if (data)
                    return this.buffer.push(data);
                if (!this.buffer.length)
                    return;
                this.isBusy = true;
                console.log("CALLING BUFFER", this.buffer.length);
                return this.buffer.splice(0, this.buffer.length).reduce((x, data) => new Promise(Rr => {
                    x.finally(() => {
                        const pipeline = data["@pipeline"] ? `${data["@pipeline"]}` : undefined;
                        const service = data["@service"] ? `${data["@service"]}` : "/";
                        (0, webAppModule_1.sending)([data], data["@context"], service, pipeline).finally(() => {
                            Rr();
                        });
                    });
                }), Promise.resolve()).finally(() => {
                    this.isBusy = false;
                    if (this.buffer.length) {
                        this.dataCallback(type, id, topic, host, null, timeStamp);
                    }
                });
            }
            else {
                this.isBusy = true;
                this.buffer.push(data);
                var o = this.buffer.splice(0, this.buffer.length);
                o.reduce((x, dd) => new Promise(Rr => {
                    x.finally(() => {
                        const pipeline = dd["@pipeline"] ? `${dd["@pipeline"]}` : undefined;
                        const service = dd["@service"] ? `${dd["@service"]}` : "/";
                        (0, webAppModule_1.sending)([dd], dd["@context"], service, pipeline).finally(() => {
                            Rr();
                        });
                    });
                }), Promise.resolve()).finally(() => {
                    this.isBusy = false;
                    if (this.buffer.length)
                        this.dataCallback(type, id, topic, host, null, timeStamp);
                });
            }
        }
        local.debug("Data Change", type, id, data, host, timeStamp);
    }
    ;
    setupSystemDatabase(conn) {
        return new Promise((res1, rej) => {
            res1();
        });
    }
    setupWebRoute(app) {
        return new Promise(res => {
            new route_1.default(app, undefined, this.SendEvent || undefined);
            res();
        });
    }
    _setup() {
        webAppModule_1.StreamingEvent.addListener(SYS_CONFIG, (args) => {
            const cfg = JSON.parse(args);
            local.debug("Event Module received, arg", args);
        });
        return Promise.resolve();
    }
    /*
    dataCB(type:string, data: any, ver: "ld"|"raw"|"v2"):KeyValuePair<any>[]{
        const inst=OrionEventDataModel.instance;
        const mp = inst.EventMapping[type];
        if(!mp)throw "no data model defined"
        return mp.map(x=>UpdateModel(x[1],data,ver));
    }*/
    static create(app, config) {
        return new EventManagerModule(app, { channel: config.channel || "@APP_LOG" }, config.post);
    }
}
exports.EventManagerModule = EventManagerModule;
function seed(broadcast = (() => { })) {
}
