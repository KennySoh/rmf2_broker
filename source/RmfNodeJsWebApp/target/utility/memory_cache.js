"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.MemoryCache = exports.StreamingEvent = void 0;
const redis_1 = require("redis");
require("@rmf/sharedlibrary");
const events_1 = __importDefault(require("events"));
const sharedlibrary_1 = require("@rmf/sharedlibrary");
exports.StreamingEvent = new events_1.default.EventEmitter();
const logger = (0, sharedlibrary_1.getLog)();
class MemoryCache {
    constructor(host, db = 15, timeOut, user, pwd) {
        this.receiveEvent = undefined;
        this.timeOut = timeOut;
        if (MemoryCache.instance)
            throw "Memory Cache already created";
        MemoryCache.instance = this;
        this.config = {
            url: host || (process.env.HOST_REDIS ? `redis://${process.env.HOST_REDIS}:${process.env.PORT_REDIS || "6379"}` : undefined) || "redis://127.0.0.1:6379",
            username: user || process.env.REDIS_USERNAME,
            password: pwd || process.env.REDIS_PASSWORD,
            database: (db < 0 || db > 15) ? 15 : db
        };
        this.client = (0, redis_1.createClient)(this.config);
        this.client.on("error", (err) => {
            logger.error("Redis disconnected", err);
            process.exit(1);
        });
    }
    flush() {
        return new Promise(res => {
            this.client.flushDb().finally(() => {
                res();
            });
        });
    }
    connect() {
        return new Promise((res, rej) => {
            this.client.connect().then(() => {
                res(this);
            }).catch((ex) => {
                logger.error(ex);
                rej(ex);
            });
        });
    }
    getKey(service, path) {
        return `data-cache-${service || ""}-${path || ""}`;
    }
    getCache(service, path) {
        return new Promise((res, rej) => {
            this.client.get(this.getKey(service, path)).then((d) => {
                res(JSON.parse(d || "{}"));
            }).catch(rej);
        });
    }
    setCache(service, path, data, timeOut) {
        return new Promise((res, rej) => {
            this.client.set(this.getKey(service, path), JSON.stringify(data), { EX: timeOut || this.timeOut }).then(() => res()).catch(rej);
        });
    }
    close() {
        return this.client.shutdown("SAVE");
    }
}
exports.MemoryCache = MemoryCache;
