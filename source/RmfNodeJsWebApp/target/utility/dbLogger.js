"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.myAppenderModule = exports.val = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const memory_cache_1 = require("./memory_cache");
const drivers_1 = require("@rmf/drivers");
const database_1 = require("./database");
exports.val = 0;
class Logger {
    constructor(conn, schema, table, evt) {
        this.err = false;
        this.busy = false;
        this.buffer = [];
        this.event = evt;
        this.connStr = conn;
        this.inv = setInterval(() => {
            if (this.buffer.length === 0)
                return;
            this.save().finally(() => {
            });
        }, 6000);
        if (!conn.length) {
            this.err = true;
            return;
        }
        if (this.event) {
            const db = (0, database_1.getConnectionConfig)(conn);
            if (!db)
                return;
            const name = `@${this.event || "APP_LOG"}`;
            drivers_1.DbDriver.drivers[db.driver].create(name, db.config).then(conn => {
                conn.connect().then(c => {
                    if (c) {
                        this.entity = new drivers_1.CustomTable(name, table, schema, false, true, [
                            new sharedlibrary_1.ColumnString("_id", undefined, 36, true),
                            new sharedlibrary_1.ColumnDate("startTime"),
                            new sharedlibrary_1.ColumnString("categoryName", "string", 256),
                            new sharedlibrary_1.ColumnString("level", "string", 16),
                            new sharedlibrary_1.ColumnString("data", "multiline")
                        ]);
                        this.conn = c;
                    }
                    else {
                        this.err = true;
                    }
                    this.conn = c;
                });
            }).catch((ex) => {
                console.error(ex);
                this.err = true;
            });
        }
    }
    save() {
        return new Promise(Res => {
            var _a;
            if (this.buffer.length === 0 || this.busy)
                return Res();
            this.busy = true;
            const y = this.buffer.splice(0, this.buffer.length);
            if (this.entity && this.conn) {
                y.forEach((a, i) => {
                    a._id = a._id + (`${i}`.padStart(3, "0"));
                });
                (_a = this.conn) === null || _a === void 0 ? void 0 : _a.insert(this.entity, ...y).then(() => {
                }).catch(ex => {
                    console.error(ex);
                }).finally(() => {
                    this.busy = false;
                });
            }
            else {
                this.busy = false;
            }
        });
    }
    writeLog(loggingEvent) {
        const x = { _id: `${new Date().getTime()}`, startTime: loggingEvent.startTime, categoryName: loggingEvent.categoryName, level: loggingEvent.level.levelStr, data: loggingEvent.data.map(a => {
                if (typeof a === "object") {
                    if (a instanceof Date)
                        return a.toISOString();
                    return JSON.stringify(a);
                }
                return a ? `${a}` : "null";
            }).join(" ")
        };
        try {
            if (this.event)
                memory_cache_1.StreamingEvent.emit(this.event, JSON.stringify(x));
        }
        catch (ex) {
            console.error(ex, x);
        }
        if (this.err) {
            this.buffer.splice(0, this.buffer.length);
            return;
        }
        this.buffer.push(x);
        if (this.conn) {
            this.save().finally(() => { });
        }
    }
}
exports.myAppenderModule = {
    type: {
        configure: (config, layout) => {
            /* ...your appender config... */
            const x = new Logger(config.connect, config.schema, config.table, config.event);
            return x.writeLog.bind(x);
        }
    }
};
