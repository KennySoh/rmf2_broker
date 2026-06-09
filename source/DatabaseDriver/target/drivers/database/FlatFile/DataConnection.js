"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseConnection = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DatabaseServer_1 = require("./DatabaseServer");
const fs_1 = __importDefault(require("fs"));
const path_1 = __importDefault(require("path"));
const worker_threads_1 = require("worker_threads");
const root_1 = require("../../../root");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
class TempDB extends drivers_1.TableDataDB {
    constructor(name, column) {
        super(name, name + ".table01", "master", true, true, column.map(x => {
            switch (x.type) {
                case "date": return new sharedlibrary_1.ColumnDate(x.name);
                case "integer": return new sharedlibrary_1.ColumnInteger(x.name);
                case "number": return new sharedlibrary_1.ColumnFloat(x.name);
                case "string": return new sharedlibrary_1.ColumnString(x.name, "string");
            }
        }));
    }
    change(column) {
        this._columns = column.map(x => {
            switch (x.type) {
                case "date": return new sharedlibrary_1.ColumnDate(x.name);
                case "integer": return new sharedlibrary_1.ColumnInteger(x.name);
                case "number": return new sharedlibrary_1.ColumnFloat(x.name);
                case "string": return new sharedlibrary_1.ColumnString(x.name, "string");
            }
        });
    }
}
class DatabaseConnection extends drivers_1.DbConnection {
    dispose() {
        return new Promise(res => {
            fs_1.default.rmdir("./data/" + this.name, { recursive: true }, () => {
                delete DatabaseConnection.inst[this.name];
                delete drivers_1.TableDataDB.all_instances[`${DatabaseServer_1.SCHEMA}.${DatabaseServer_1.TABLE}`];
                res();
            });
        });
    }
    get type() {
        return "FlatFile";
    }
    constructor(name, driver, config, noRegister) {
        super(name, driver, config, noRegister);
        this.column = [];
        this._config = config;
        try {
            const d = fs_1.default.readFileSync("./data/" + this.name + "/config_file", { encoding: "utf-8" });
            const he = d.indexOf("\n");
            const _u = (he > 0 ? d.substring(0, he).trim() : d).split(config.delimiter);
            const u = config.header ? _u : _u.map((c, i) => `Column_${i}`);
            const cfg = Object.entries(config.config || {}).reduce((p, c) => {
                switch (c[1].toLowerCase()) {
                    case "integer":
                        p[c[0]] = "integer";
                        break;
                    case "number":
                        p[c[0]] = "number";
                        break;
                    case "date":
                        p[c[0]] = "date";
                        break;
                    default:
                        p[c[0]] = "string";
                        break;
                }
                return p;
            }, {});
            const col = u.map(x => ({ type: cfg[x.trim()] || "string", name: x.trim() }));
            if (DatabaseConnection.inst[name]) {
                DatabaseConnection.inst[name].change(col);
            }
            else {
                DatabaseConnection.inst[name] = new TempDB(name, col);
            }
            this.column = col;
        }
        catch (ex) {
            logger.error(ex);
        }
    }
    read(entity, criteria) {
        const tableName = `"${entity.schema}"."${entity.table}"`;
        return new Promise((res, rej) => {
            const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, "../../.."), "drivers/database/FilesData/worker.js"), {
                workerData: { col: this.column, stmt: ["", criteria], config: this.Config, schema: entity.schema, table: entity.table, root: (0, root_1.getRoot)(__dirname, null), name: this.name },
                env: process.env
            });
            worker.on("message", (data) => {
                worker.terminate().finally(() => {
                    res({
                        data: data.data, count: data.count
                    });
                });
            });
            worker.on("error", (err) => {
                worker.terminate().finally(() => {
                    rej(err);
                });
            });
        });
    }
    raw_search(statement, seq) {
        const temp = (0, drivers_1.parseStatement)(statement);
        return new Promise((r, rej) => {
            const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, "../../.."), "drivers/database/FilesData/worker.js"), {
                workerData: { stmt: temp, config: this.Config, name: this.name, root: (0, root_1.getRoot)(__dirname, null) },
                env: process.env
            });
            worker.on("message", (data) => {
                worker.terminate().finally(() => {
                    r({ data: data.data, column: data.column });
                });
            });
            worker.on("error", (err) => {
                worker.terminate().finally(() => {
                    rej(err);
                });
            });
        });
    }
    insert(entity, ...data1) {
        return Promise.reject("Not implemented");
    }
    updateByCriteria(entity, data, criteria) {
        return Promise.reject("not implemented");
    }
    removeByCriteria(entity, criteria) {
        return Promise.reject("not implementerd");
    }
    transact() {
        return Promise.reject("not implementerd");
    }
    commit(trans) {
        return Promise.reject("not implementerd");
    }
    rollback(trans) {
        return Promise.reject("not implementerd");
    }
    _connect() {
        return Promise.resolve(true);
    }
    _close() {
        return Promise.resolve();
    }
    clone() {
        return new DatabaseConnection(this.name, this.driver, this._config, true);
    }
}
exports.DatabaseConnection = DatabaseConnection;
DatabaseConnection.inst = {};
