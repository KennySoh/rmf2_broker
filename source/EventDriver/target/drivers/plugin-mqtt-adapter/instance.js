"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.StreamerInstance = void 0;
const log4js_1 = __importDefault(require("log4js"));
const mqtt_1 = require("mqtt");
const drivers_1 = require("@rmf/drivers");
const logger = log4js_1.default.getLogger("plugin-mqtt");
class StreamerInstance extends drivers_1.Streamer {
    constructor(id, config, data, status, driver) {
        super(id, config, data, status, driver);
        this.callback = (topic, buffer) => { return buffer || null; };
        this._init();
    }
    _init() {
        var config = this.config;
        if (config.dataCallback && config.dataCallback.length) {
            const cb = config.dataCallback.trim().toLowerCase() || "";
            if (cb === "buffer") {
                this.callback = (topic, buffer) => {
                    if (!buffer)
                        return null;
                    var uint32 = new Uint32Array(1);
                    uint32[0] = buffer.length;
                    var sz = Buffer.from(uint32);
                    return Buffer.concat([sz, buffer]);
                };
                return;
            }
            else {
                this.callback = new Function("topic", "data", config.dataCallback);
            }
        }
        else {
            this.callback = (topic, buffer) => {
                try {
                    var txt = buffer ? buffer.toString("utf-8") : null;
                    return txt ? JSON.parse(txt) : null;
                }
                catch (ex) {
                    logger.error(ex);
                    return buffer;
                }
            };
        }
    }
    _subscribe() {
        return new Promise(res => {
            if (this.client) {
                var t = ((this.config.topics || []).length == 0) ? ["TEST"] : this.config.topics;
                t = t.map(js => {
                    var _a;
                    try {
                        return ((_a = JSON.parse(js).key) === null || _a === void 0 ? void 0 : _a.topic) || "TEST";
                    }
                    catch (ex) {
                        return js;
                    }
                });
                this.client.subscribe(t, (err => {
                    this.status(this.id, "connected", new Date());
                    res(err ? false : true);
                }));
            }
            else {
                res(false);
            }
        });
    }
    connect() {
        var a = { reconnectPeriod: 0 };
        if (this.config.userId && this.config.password) {
            a.username = this.config.userId;
            a.password = this.config.password;
        }
        return new Promise(res => {
            var _a, _b, _c;
            this.client = (0, mqtt_1.connect)(this.config.url, a);
            (_a = this.client) === null || _a === void 0 ? void 0 : _a.on("message", (topic, payload) => {
                var cb = this.callback(topic, payload);
                this.data(this.id, topic, cb || {}, new Date());
            });
            var ret = false;
            (_b = this.client) === null || _b === void 0 ? void 0 : _b.on("connect", () => {
                ret = true;
                res(this);
            });
            (_c = this.client) === null || _c === void 0 ? void 0 : _c.on("error", (err => {
                var _a;
                (_a = this.client) === null || _a === void 0 ? void 0 : _a.end();
                this.client = undefined;
                if (!ret)
                    res(this);
                ret = false;
                this.close("ERROR");
            }));
        });
    }
    _close(err) {
        if (this.client) {
            this.client.end();
        }
        return Promise.resolve();
    }
}
exports.StreamerInstance = StreamerInstance;
