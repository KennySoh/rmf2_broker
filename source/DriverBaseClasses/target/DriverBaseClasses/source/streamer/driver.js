"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.StreamDriverFactory = exports.SECRET = exports.RESET_FAILED = void 0;
const os_1 = __importDefault(require("os"));
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const host = os_1.default.hostname();
const logger = (0, sharedlibrary_1.getLog)();
const local = (0, sharedlibrary_1.getLog)("local");
exports.RESET_FAILED = "%RESET_FAILED%";
exports.SECRET = "`123`12`12";
class StreamDriverFactory {
    browse(id, config, node) {
        return null;
    }
    constructor(data, status, register, ...columns) {
        this.parent = [];
        if (register) {
            if (this.id() in StreamDriverFactory.driver) {
                logger.fatal(`${this.id()} is already created`);
                throw "instance already exist";
            }
            StreamDriverFactory.driver[this.id()] = this;
        }
        var url = null, topics = null;
        var temp = columns.reduce((p, c) => {
            if (c.name == "url") {
                url = c;
                return p;
            }
            if (c.name == "topics") {
                topics = c;
                return p;
            }
            p.push(c);
            return p;
        }, []);
        if (!url) {
            url = new sharedlibrary_1.ColumnString("url", "string", undefined, undefined, { required: true });
        }
        if (!topics) {
            topics = new sharedlibrary_1.ColumnOptions("topics", [], undefined, { description: null, meta: null });
        }
        this.parent = [url, topics, ...temp];
        this.data_update = data;
        this.status_update = status;
    }
    connect(id, config) {
        const m = this.parent.filter(x => x.type === "string" && x.SubType === "password");
        const y = Object.assign({}, config);
        m.forEach(c => {
            if (`${y[c.name]}`.startsWith("\t")) {
                try {
                    y[c.name] = (0, sharedlibrary_1.decrypt)(Buffer.from(`${y[c.name]}`.substring(1), "base64"), exports.SECRET);
                }
                catch (ex) {
                    logger.error(ex, y[c.name]);
                }
            }
        });
        try {
            return new Promise((resolve, reject) => {
                this.status_update("streamer", id, "created", new Date());
                this._connect(id, config, this.data_update, this.status_update).then(client => {
                    this.status_update("streamer", id, "connected", new Date());
                    logger.info("Streaming pipeline executed");
                    resolve(client);
                }).catch(err => {
                    reject(err);
                });
            });
        }
        catch (ex) {
            return Promise.reject(ex);
        }
    }
    //#endregion internal
    config() {
        const url = this.parent.filter(x => x.name === "url")[0] || new sharedlibrary_1.ColumnString("url", "string", 260);
        const topics = this.parent.filter(x => x.name === "topics")[0] || new sharedlibrary_1.ColumnOptions("topics", []);
        return [url, topics, ...this.parent.filter(x => x.name !== "url" && x.name !== "topics")];
    }
}
exports.StreamDriverFactory = StreamDriverFactory;
//#region internal 
StreamDriverFactory.driver = {};
