"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.StreamerInstance = void 0;
const callback_api_1 = require("amqplib/callback_api");
const uuid_1 = require("uuid");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
const local = (0, sharedlibrary_1.getLog)("local");
class StreamerInstance extends drivers_1.Streamer {
    constructor(id, config, data, status, driver) {
        super(id, config, data, status, driver);
        this.callback = (topic, buffer) => { return buffer || null; };
        this.client = undefined;
        this._init();
    }
    _init() {
        var _a;
        var config = this.config;
        if (config.dataCallback && config.dataCallback.length) {
            const cb = ((_a = config.dataCallback) === null || _a === void 0 ? void 0 : _a.trim().toLowerCase()) || "";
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
                this.callback = (topic, buffer) => {
                    var txt = buffer ? buffer.toString("utf-8") : null;
                    if (txt) {
                        try {
                            return JSON.parse(txt);
                        }
                        catch (ex) {
                            return { value: txt };
                        }
                    }
                    return null;
                };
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
        return new Promise(res1 => {
            const _topics = (this.config.topics || [""]);
            const topics = _topics.filter((x, i) => _topics.indexOf(x) === i);
            if (topics.length === 0)
                topics.push("");
            logger.debug("subscribing ............", this.id);
            const queue = topics.map(qu => {
                const unique = qu.startsWith("#");
                if (unique) {
                    qu = qu.substring(1);
                }
                else {
                    if (qu.startsWith("$"))
                        qu = qu.substring(1);
                }
                return new Promise(res => {
                    if (this.client) {
                        this.client.createChannel((err, channel) => {
                            if (err) {
                                logger.error("MQ channel create error", err);
                                return res(false);
                            }
                            channel.assertExchange(qu, "fanout", { durable: true }, (err, exchange) => {
                                var _a;
                                if (err) {
                                    logger.error("MQ exchange create error", err);
                                    return channel.close(() => res(false));
                                }
                                const maq = `${qu}-${process.env.APP_NAME || process.env.NAME || "app"}`;
                                const qus = unique ? [(0, sharedlibrary_1.replaceAll)((0, uuid_1.v4)(), "-", "")] : [maq, ...((_a = this.config.queue) === null || _a === void 0 ? void 0 : _a.map(x => `${qu}-${x}`)) || []];
                                Promise.all(qus.map(aq => {
                                    return new Promise(rr => {
                                        logger.debug("creating queue", aq, "and listening to ", qu);
                                        channel.assertQueue(aq, { durable: true, autoDelete: true }, (err, q) => {
                                            if (err) {
                                                logger.error("MQ create queue create error 123", qu, err);
                                                return channel.close(() => rr(false));
                                            }
                                            channel.bindQueue(aq, qu, "", undefined, (err, ok) => {
                                                if (err) {
                                                    logger.error("MQ bind queue create error");
                                                    return channel.close(() => rr(false));
                                                }
                                                channel.consume(aq, (msg) => {
                                                    if (msg === null)
                                                        return;
                                                    let ret = this.callback(qu, msg.content);
                                                    if (ret !== null && !Buffer.isBuffer(ret)) {
                                                        ret = Object.entries(ret).reduce((p, c) => {
                                                            p[c[0]] = c[1];
                                                            return p;
                                                        }, {});
                                                    }
                                                    const availHeader = ["pipeline", "context", "service"];
                                                    availHeader.forEach(x => {
                                                        var _a;
                                                        if ((_a = msg.properties.headers) === null || _a === void 0 ? void 0 : _a[x]) {
                                                            ret = Object.assign({ [`@${x}`]: msg.properties.headers[x] }, ret);
                                                        }
                                                    });
                                                    this.data(this.id, qu, ret || {}, new Date(), false);
                                                    channel.ack(msg);
                                                });
                                                return rr(true);
                                            });
                                        });
                                    });
                                })).then(x => {
                                    res(x.reduce((p, c) => p || c, false));
                                });
                            });
                        });
                    }
                    else {
                        logger.error("no queue");
                        res(false);
                    }
                });
            });
            Promise.all(queue).then((o) => {
                res1(true);
            });
        });
    }
    connect() {
        return new Promise((res, rej) => {
            var _a;
            (0, callback_api_1.connect)({
                protocol: ((_a = this.config.protocol) === null || _a === void 0 ? void 0 : _a.length) ? this.config.protocol : "amqp",
                hostname: this.config.url || "localhost",
                username: this.config.userId || undefined,
                password: this.config.password || undefined,
                vhost: this.config.vhost || "/",
                port: 5672
            }, (err, conn) => {
                err && logger.error(err);
                if (err)
                    return rej("connection error");
                logger.info("RabbitMQ Streaming system CONNECTED....");
                this.client = conn;
                res(this);
            });
        });
    }
    _close(err) {
        return new Promise(res => {
            this.client ? this.client.close(() => res()) : res();
        });
    }
}
exports.StreamerInstance = StreamerInstance;
