"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Streamer = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const index_1 = require("../index");
const driver_1 = require("./driver");
const local = (0, sharedlibrary_1.getLog)("local");
class Streamer {
    constructor(id, config, data, status, driver) {
        this.__internal = false;
        this.current_status = "unknown";
        if (id !== "\t") {
            if (Streamer.instance[id]) {
                throw "Streaming driver instance already existed";
            }
            Streamer.instance[id] = this;
        }
        this.config = config;
        this.id = id;
        this._data = data;
        this.__status = status;
        this.driver = driver;
        this._init();
    }
    reset() {
        return new Promise(res => {
            this._init();
            this.connect().then((c) => {
                c.subscribe().then((ok) => {
                    if (!ok) {
                        return this.close(driver_1.RESET_FAILED).then(() => res(false));
                    }
                    res(true);
                }).catch(() => {
                    this.close(driver_1.RESET_FAILED).then(() => res(false));
                });
            }).catch(() => {
                this.close(driver_1.RESET_FAILED).then(() => res(false));
            });
        });
    }
    subscribe() {
        return new Promise((resolve, reject) => {
            return this._subscribe().then(() => {
                this.errorMessage = undefined;
                this.status(this.id, "running", new Date());
                resolve(true);
            }).catch(err => {
                this.errorMessage = err || "Error message";
                this.status(this.id, "error", new Date());
                resolve(false);
            });
        });
    }
    status(id, status, timestamp) {
        if (status != this.current_status) {
            this.current_status = status;
            this.__status("streamer", id, status, timestamp);
        }
    }
    data(id, topics, data, timeStamp, isTable) {
        if (data === null)
            return;
        if (Buffer.isBuffer(data)) {
            return this._data("@buffer", id, topics, "", data, timeStamp);
        }
        if (typeof data !== "object" || Array.isArray(data)) {
            local.error("invalid object", data);
            return;
        }
        const d = data;
        if (d.type && d.host && d.id) {
            this._data(d.type, id, topics, d.host || "unknown host", d, d.timestamp ? new Date(d.timestamp) : new Date());
        }
        else {
            const _type = d.type || "unknown type";
            const _id = id || "-";
            const _host = d.host || "00000000";
            this._data(_type, _id, topics, _host, data || {}, d.timestamp ? new Date(d.timestamp) : new Date());
        }
    }
    //virtual
    close(err, notry) {
        this.errorMessage = err;
        this.status(this.id, "closing", new Date());
        if (this.handler)
            clearInterval(this.handler);
        return new Promise(resolve => {
            if (err === undefined) {
                index_1.StreamerEvent.emit("close", this.id);
            }
            this._close(err).finally(() => {
                this.status(this.id, err ? "error" : "closed", new Date());
                if (err && err !== driver_1.RESET_FAILED) {
                    index_1.StreamerEvent.emit("error", this.id);
                }
                resolve();
            });
        });
    }
    get_status() {
        return this.current_status;
    }
}
exports.Streamer = Streamer;
//#region internal
Streamer.instance = {};
Streamer.DataCache = { time: new Date(), data: {}, status: { database: {}, app: {}, storage: {}, streamer: {}, publisher: {}, web: {}, notify: {} }, system: {} };
