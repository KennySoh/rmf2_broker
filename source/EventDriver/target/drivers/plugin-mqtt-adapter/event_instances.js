"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.CustomPublisherInstance = void 0;
const mqtt_1 = require("mqtt");
const log4js_1 = __importDefault(require("log4js"));
const drivers_1 = require("@rmf/drivers");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const logger = log4js_1.default.getLogger("mqtt");
class CustomPublisherInstance extends drivers_1.EventInstance {
    _init() {
    }
    _close(err) {
        if (this.client) {
            this.client.end();
        }
        return Promise.resolve();
    }
    connect(isNew) {
        var self = this;
        this.client = (0, mqtt_1.connect)(this.config.url, {
            username: this.config.userId,
            password: this.config.passwd,
            clean: true,
            clientId: this.id
        });
        return new Promise((res, rej) => {
            if (this.client) {
                this.client.on('connect', function (err) {
                    res(self);
                });
                this.client.on("error", function (err) {
                    logger.error(err);
                    rej();
                });
            }
            else {
                rej();
            }
        });
    }
    //#region internal
    constructor(id, config, status, driver) {
        super(id, config, status, driver);
    }
    //#endregion
    publish(type, id, host, data, timestamp, topic) {
        if (!this.client || Buffer.isBuffer(data))
            return;
        if (this.config.topics.length === 0 || (topic && topic.length === 0))
            return;
        const cl = this.client;
        const dict = (topic || []).reduce((p, c) => { p[c[0]] = true; return p; }, {});
        const ind = topic === null ? this.config.topics : this.config.topics.filter(x => dict[x]);
        ;
        if (ind.length === 0)
            ind.push(this.config.topics[0]);
        ind.forEach(x => {
            cl.publish(x, JSON.stringify(Object.assign({ type, id, host }, (0, sharedlibrary_1.isElement)(data) || Array.isArray(data) ? { value: data } : data)));
        });
    }
}
exports.CustomPublisherInstance = CustomPublisherInstance;
