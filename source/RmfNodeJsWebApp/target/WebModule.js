"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.WebModule = void 0;
const fs_1 = __importDefault(require("fs"));
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
class WebModule {
    webBroadcast(data, type) {
        this.app.websSocketIo(this.name, data, type);
    }
    dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
    }
    statusCallback(type, id, status, timestamp) {
    }
    SendEvent(type, id, data, timestamp, topic) {
        this.app.sendEvent(type, id, data, timestamp, topic);
    }
    addController(ctrl, protect) {
        this.app.addWebController(!!protect, () => ctrl);
    }
    addControllerFunc(ctrl, protect) {
        this.app.addWebController(!!protect, ctrl);
    }
    get SysConnName() {
        return this.app.SysConnName;
    }
    get SysConnection() {
        return this.app.SysConnection;
    }
    constructor(app, config) {
        this.tables = [];
        this.app = app;
        app.addInitiate(this.setupSystemDatabase.bind(this));
        app.addWebRoute(this.setupWebRoute.bind(this));
        this.config = config;
        app.modules.push(this);
    }
    setup() {
        return new Promise((res, rej) => {
            this._setup().then(() => {
                res();
            }).catch(rej);
        });
    }
    static seed() {
        const logger = (0, sharedlibrary_1.getLog)("local");
        const seed = process.argv.indexOf("seed");
        const file = process.argv[seed + 2];
        const driverName = process.argv[seed + 1];
        return new Promise(res => {
            if (seed >= 0) {
                logger.debug("....", file);
                const driver = Object.entries(drivers_1.DbDriver.drivers).filter(x => x[0].toUpperCase() === (driverName || "").toUpperCase())[0];
                if (!driver) {
                    logger.debug(Object.keys(drivers_1.DbDriver.drivers).join(", "));
                    res();
                    return;
                }
                const t = drivers_1.TableDataDB.all_avail.filter(x => !x.isView);
                const u = t.map(a => {
                    return (driver[1].createSql(a));
                }).join("\n\n");
                if (file) {
                    fs_1.default.writeFile(file, u, { encoding: "utf-8" }, () => {
                        res();
                    });
                }
                else {
                    logger.debug(u);
                    res();
                }
            }
            else {
                res();
            }
        });
    }
}
exports.WebModule = WebModule;
