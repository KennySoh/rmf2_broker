"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.DataLoggerModule = exports.TimeSeriesLogger = void 0;
exports.seed = seed;
const webAppModule_1 = require("@rmf/webAppModule");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const uuid_1 = require("uuid");
const route_1 = __importDefault(require("./route"));
const local = (0, sharedlibrary_1.getLog)("local");
const logger = (0, sharedlibrary_1.getLog)();
const SYS_CONFIG = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE;
const LOGGER_NAME = "@DATA_LOGGER@";
const LOGGER_SCHEMA = "RMF_LOGGER";
const LOGGER_COLUMN = [
    new sharedlibrary_1.ColumnString("uid", "string", 256, true),
    new sharedlibrary_1.ColumnString("id", "string", 256, true),
    new sharedlibrary_1.ColumnString("type", "string", 256, true),
    new sharedlibrary_1.ColumnComplex("data", [], false),
    new sharedlibrary_1.ColumnDate("timestamp", false)
];
class TimeSeriesLogger extends drivers_1.TableDataDB {
    constructor(driver, table, schema, mode = "") {
        super(driver, `${"---"}`, `${schema}`, false, false, LOGGER_COLUMN);
        this.mode = "";
        this.internal = table;
        this.mode = mode;
        TimeSeriesLogger.instance = this;
    }
    createTable(name, conn) {
        return new Promise(rr => {
            if (this._table === name)
                return rr();
            const dr = drivers_1.DbConnection.connections[this.driver];
            console.log("CREATE2", this._table, name, Object.keys(drivers_1.DbConnection.connections), this.driver);
            (conn ? Promise.resolve(conn) : new Promise((res, j) => {
                console.log(this.driver, dr.name);
                dr.connect().then(e => {
                    res(e);
                }).catch(ex => {
                    console.error(ex);
                    j(ex);
                });
            })).then(c => {
                this._table = name;
                try {
                    const sql = dr.driver.createSql(this);
                    c.raw_search(sql, dr.driver.sequence()).then(() => {
                        if (!conn)
                            return c.close().finally(rr);
                        rr();
                    }).catch(ex => {
                        console.error(ex);
                        rr();
                    });
                }
                catch (Ex) {
                    rr();
                }
            }).catch(ex => {
                console.error(ex);
                rr();
            });
        });
    }
    get cuurentTableName() {
        const d = new Date();
        switch (this.mode) {
            case "day": return `${this.internal}-${d.toDateString()}`;
            case "month": return `${this.internal}-${d.getFullYear()}-${d.getMonth() + 1}`;
            case "year": return `${this.internal}-${d.getFullYear()}`;
        }
        return this.internal;
    }
}
exports.TimeSeriesLogger = TimeSeriesLogger;
class DataLoggerModule extends webAppModule_1.WebModule {
    shutdown() {
        clearInterval(this.inv);
        return (this.connection ? this.connection.close() : Promise.resolve());
    }
    get name() { return "data_loggers"; }
    writeData(data) {
        return new Promise((res, rej) => {
            if (this.connection === null)
                return rej("error connection");
            const c = this.connection;
            this.logTable.createTable(this.logTable.cuurentTableName, c).finally(() => {
                this.lastUpdate = new Date().getTime() + 60000;
                c.insert(this.logTable, ...data.map(c => ({ id: c.id, uid: (0, uuid_1.v4)(), data: c, type: c.type, timestamp: new Date(c.timestamp) && new Date() }))).then(() => res()).catch(rej);
            });
        });
    }
    constructor(app, config) {
        super(app, config);
        this.connection = null;
        this.logTable = new TimeSeriesLogger(LOGGER_NAME, "RMF_DATA_LOGGER", LOGGER_SCHEMA, "");
        this.lastUpdate = 0;
        this.connectionStr = config.conn;
        DataLoggerModule.instance = this;
        this.inv = setInterval(() => {
            if (this.connection && new Date().getTime() > this.lastUpdate) {
                const c = this.connection;
                this.logTable.createTable(this.logTable.cuurentTableName, c).then(x => {
                    c.read(this.logTable, { pagination: { page_size: 1, current_page: 0 } }).finally(() => { });
                });
            }
        }, 60 * 1000);
    }
    dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
    }
    ;
    setupSystemDatabase(conn) {
        return new Promise((res1, rej) => {
            const dbConfig = (0, webAppModule_1.getConnectionConfig)(this.connectionStr);
            if (!dbConfig)
                return rej("Error setting logger database");
            dbConfig.name = LOGGER_NAME;
            const dr = Object.entries(drivers_1.DbDriver.drivers).filter(x => x[0].toLowerCase() === dbConfig.driver.toLowerCase())[0];
            if (!dr)
                return rej({ code: 404, message: "no database driver for loggers" });
            dr[1].create(dbConfig.name, dbConfig.config).then(c => {
                c.connect().then(a => {
                    this.connection = a;
                    this.logTable.createTable(this.logTable.cuurentTableName, a).then(x => {
                        res1();
                    }).catch(ex => {
                        console.error(ex);
                        res1();
                    });
                }).catch(rej);
            });
        });
    }
    setupWebRoute(app) {
        return new Promise(res => {
            new route_1.default(app, this.writeData.bind(this), {});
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
        return new DataLoggerModule(app, config);
    }
}
exports.DataLoggerModule = DataLoggerModule;
function seed(broadcast = (() => { })) {
}
