"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.CustomPublisherInstance = void 0;
const callback_api_1 = require("amqplib/callback_api");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
const local = (0, sharedlibrary_1.getLog)("local");
class CustomPublisherInstance extends drivers_1.EventInstance {
    _init() {
    }
    _close(err) {
        return new Promise(res => {
            if (this.client)
                return this.client.close(res);
            res();
        });
    }
    connect(isNew) {
        return new Promise((res, rej) => {
            var _a;
            (0, callback_api_1.connect)({
                protocol: ((_a = this.config.protocol) === null || _a === void 0 ? void 0 : _a.length) ? this.config.protocol : "amqp",
                hostname: this.config.url,
                username: this.config.userId || undefined,
                password: this.config.password || undefined,
                vhost: this.config.vhost || "/",
                port: 5672
            }, (err, conn) => {
                if (err) {
                    logger.error("MQ Pub connection error", err);
                    return rej("connection error");
                }
                this.client = conn;
                conn.createChannel((err, channel) => {
                    if (err) {
                        logger.error("MQ Pub Channel connection error", err);
                        return conn.close((rej));
                    }
                    this.config.topics.reduce((p, c) => {
                        return new Promise(res => {
                            p.then(cs => {
                                cs.assertExchange(c, "fanout", { durable: true }, (err, mom) => {
                                    if (err) {
                                        logger.error("MQ Pub Exchange connection error");
                                        return res(cs);
                                    }
                                    err && logger.error("PUB_EXCHANGE ERRIR, ", err);
                                    res(cs);
                                });
                            });
                        });
                    }, Promise.resolve(channel)).then(cc => {
                        this.channel = cc;
                        res(this);
                    });
                });
            });
        });
    }
    //#region internal
    constructor(id, config, status, driver) {
        super(id, config, status, driver);
    }
    //#endregion
    publish(type, id, host, data, timestamp, topic) {
        if (this.config.topics.length === 0 || Buffer.isBuffer(data) || !this.channel)
            return;
        if (!topic || topic.length === 0)
            return;
        const def = topic[0];
        const dict = topic.reduce((p, c) => { p[c[0]] = true; return p; }, {});
        const ch = this.channel, top = topic === null ? this.config.topics : (this.config.topics.filter(x => dict[x]));
        if (top.length === 0)
            top.push(def);
        top.forEach(t => {
            ch.publish(t, "", Buffer.from(JSON.stringify({ type, id, host, data, timestamp: timestamp.getTime() })));
        });
    }
}
exports.CustomPublisherInstance = CustomPublisherInstance;
