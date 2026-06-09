"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.CustomTable = exports.SystemDataTable = exports.TableDataDB = exports.DataModel = void 0;
const data_connection_1 = require("./data_connection");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const utility_1 = require("../utility");
const path_1 = __importDefault(require("path"));
const worker_threads_1 = require("worker_threads");
const root_1 = require("../root");
const logger = (0, sharedlibrary_1.getLog)();
class DataModel {
    constructor(schema, name, ...column) {
        this._columns = column;
        this._table = name;
        this._schema = schema;
    }
    get table() { return this._table; }
    get columns() { return this._columns; }
    get schema() { return this._schema; }
}
exports.DataModel = DataModel;
class TableDataDB extends DataModel {
    get TableType() { return "TABLE"; }
    ;
    static id(schema, table) {
        return `${schema}\t${table}`;
    }
    get eventId() {
        return `${this.schema}:${this.table}`;
    }
    get dictId() {
        return TableDataDB.id(this.schema || "", this.table);
    }
    constructor(driver, table, schema, isView, Register, columns) {
        super(schema, table, ...columns);
        this._Register = false;
        this._driver = driver;
        this._isView = !!isView;
        this._columns = columns;
        this._Register = Register;
        this._selectedCol = columns.filter(x => x.alias);
        if (Register) {
            const y = TableDataDB.all_instances[driver] || {};
            y[this.dictId] = this;
            TableDataDB.all_instances[driver] = y;
        }
        TableDataDB.all_avail.push(this);
    }
    updateColumn(col) {
        this._columns = col;
        this._selectedCol = this._selectedCol.filter(x => col.find(e => e.name === x.name));
    }
    get selectedColumn() {
        return this._selectedCol.length ? this._selectedCol : this.columns;
    }
    get driver() { return this._driver; }
    get isView() { return this._isView; }
    get isRegister() { return this._Register; }
    get className() {
        return (0, sharedlibrary_1.getClassName)(this.table);
    }
    getCriteria(id) {
        return this.columns.filter(x => x.isPK).reduce((p, c, i) => {
            p[c.name] = id[i];
            return p;
        }, {});
    }
    insert(...data) {
        if (this.isView)
            return Promise.reject("Error");
        let conn = data_connection_1.DbConnection.connections[this._driver].clone();
        return new Promise((res, rej) => {
            try {
                conn.connect().then(conn => {
                    //const tra=await conn.transact()
                    const ins = data.map(x => {
                        return this.columns.reduce((p, c) => {
                            p[c.name] = x[c.name] || x[c.display];
                            return p;
                        }, {});
                    });
                    conn.insert(this, ...ins).then(x => {
                        conn.close().finally(() => {
                            res(true);
                        });
                    }).catch(() => {
                        conn.close().finally(() => {
                            res(false);
                        });
                    });
                }).catch(() => {
                    res(false);
                });
            }
            catch (err) {
                conn.close().finally(() => {
                    rej(new sharedlibrary_1.ExtError(500, `${err}`));
                });
            }
        });
    }
    update(...data) {
        return this.__update(false, ...data);
    }
    updateAppend(...data) {
        return this.__update(true, ...data);
    }
    __update(insert, ...data) {
        var _a;
        if (this.isView)
            return Promise.reject("not implemented");
        const conn = (_a = data_connection_1.DbConnection.connections[this._driver]) === null || _a === void 0 ? void 0 : _a.clone();
        return new Promise((res, rej) => {
            const keys = this._columns.filter(x => x.isPK);
            if (!conn)
                return rej(new sharedlibrary_1.ExtError(404, "Connection not found"));
            if (keys.length === 0)
                return rej(new sharedlibrary_1.ExtError(501, "Primary key not defined in the data model"));
            if (data.length === 0)
                return rej(new sharedlibrary_1.ExtError(501, "no data to update"));
            conn.connect().then(conn => {
                const data1 = data.map(x => {
                    return this.columns.reduce((p, c) => {
                        if (x[c.display] !== undefined)
                            p[c.name] = x[c.display];
                        return p;
                    }, {});
                });
                const enc = this.columns.filter(x => x.type === "string" && x.SubType === "password");
                Promise.all(data1.map((d) => {
                    d = enc.reduce((p, c) => {
                        var _a;
                        //d = decrypt(new Buffer(d.toString().substring(1),"base64"),SYSTEM_KEY);
                        if ((_a = p[c.name]) === null || _a === void 0 ? void 0 : _a.length) {
                            const txt = `${p[c.name]}`;
                            if (txt.length) {
                                if (txt.startsWith("\t"))
                                    return p;
                                p[c.name] = "\t" + (0, sharedlibrary_1.encrypt)(`${p[c.name]}`, utility_1.SYSTEM_KEY);
                            }
                        }
                        return p;
                    }, d);
                    const mk = keys.map(x => ({ key: x.name, doc: { key: "$eq", doc: d[x.name] } }));
                    return new Promise(res => {
                        conn.updateByCriteria(this, d, mk.length === 1 ? mk[0] : { key: "$and", doc: mk }).then((u) => {
                            if (insert && (u === null || u === void 0 ? void 0 : u.length) === 0) {
                                this.insert(d).then(() => {
                                    res(d);
                                }).catch(ex => {
                                    rej(new sharedlibrary_1.ExtError(501, `${ex}`));
                                });
                            }
                            else {
                                res(u);
                            }
                        }).catch(ex => {
                            res(`${ex}`);
                        });
                    });
                })).then(ex => {
                    const y = ex.filter(x => typeof x === "string").join("\n");
                    if (y.length)
                        return rej(new sharedlibrary_1.ExtError(501, y));
                    const y1 = ex.reduce((p, c) => {
                        if (Array.isArray(c)) {
                            p.push(...c);
                        }
                        return p;
                    }, []);
                    res(y1);
                }).finally(() => {
                    conn.close().then(() => { }).catch(() => {
                        logger.error("...........");
                    });
                });
            });
        });
    }
    read(query, newColumn, system) {
        query = query || {};
        const _conn = data_connection_1.DbConnection.connections[this._driver].clone();
        //const conn = conn2.clone();
        const cfg = this.columns.reduce((p, c) => {
            p[c.display] = c.name;
            return p;
        }, {});
        return new Promise((res, rej) => {
            if (!_conn)
                return rej("no database connection");
            _conn.connect().then(conn => {
                if (!conn)
                    return rej(new Error("unable to connect " + this._driver));
                conn.read(this, query).then(a => {
                    conn.close().finally(() => {
                        const nc = Object.entries(newColumn || {}).map(x => `${x[0]}=${x[1]}`);
                        const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, ".."), "worker_threads/worker.js"), {
                            workerData: { newColumn: nc, project: query.project, data: a.data, match: cfg, root: (0, root_1.getRoot)(path_1.default.resolve(__dirname, '..'), null) },
                            env: process.env
                        });
                        worker.on("message", (data) => {
                            a.data = data;
                            worker.terminate().finally(() => {
                                res(a);
                            });
                        });
                        worker.on("error", (err) => {
                            worker.terminate().finally(() => {
                                rej(err);
                            });
                        });
                    });
                });
            });
        });
    }
    removeByCriteria(criter) {
        const _conn = data_connection_1.DbConnection.connections[this._driver].clone();
        return new Promise((res, rej) => {
            if (!_conn)
                return rej(new sharedlibrary_1.ExtError(501, "driver not found"));
            _conn.connect().then((conn) => {
                conn.read(this, { criteria: criter }).then(data => {
                    if (!data.count)
                        return res([]);
                    conn.removeByCriteria(this, criter).then(() => {
                        conn.close().finally(() => {
                            res(data.data || []);
                        });
                    }).catch(err => {
                        conn.close().finally(() => {
                            rej(new sharedlibrary_1.ExtError(501, `${err}`));
                        });
                    });
                }).catch(err => {
                    rej(new sharedlibrary_1.ExtError(501, `${err}`));
                });
            }).catch((err) => {
                rej(new sharedlibrary_1.ExtError(501, `${err}`));
            });
        });
    }
    remove(...args) {
        if (this.isView)
            return Promise.reject("Error");
        const ks = this.columns.filter(x => x.isPK);
        const cr = ks.map((e, i) => ({
            key: e.name, doc: { key: "$eq", doc: (0, utility_1.getValueToType)(e.type, args[i]) }
        }));
        return this.removeByCriteria({ key: "$and", doc: cr });
    }
    get Interface() {
        const c = (0, utility_1.getCodeClassName)(this.className);
        return `export interface i${c.substring(0, 1).toUpperCase() + c.substring(1)} extends DataSchema {
    ${this.selectedColumn.map(c => {
            return (0, utility_1.QStr)(c.display) + ":" + (0, utility_1.GetActualType)(c);
        }).join(",\n    ")}
}`;
    }
    get TypeScriptString() {
        const mxLen = this.columns.reduce((p, c) => Math.max(p, c.display.length + 2), 0);
        const mxLen2 = this.columns.reduce((p, c) => Math.max(p, c.name.length + 2), 0);
        function __(c) {
            const f1 = (0, utility_1.QStr)(c.display).padEnd(mxLen, "  ");
            const f2 = `"${c.name}",`.padEnd(mxLen2) + "\t// [data type] = " + c.type;
            return f1 + "  : " + f2;
        }
        const c = (0, utility_1.getCodeClassName)(this.className);
        return `export class ${c} extends TableDataDB<i${c.substring(0, 1).toUpperCase() + c.substring(1)}> {
    static instance: ${c};
   
    constructor(){
        super(${this.driver},"${this.table}","${this.schema}",${this.isView},${this._Register},[
            ${this.columns.map(c => {
            return (0, utility_1.GetColumnDef)(c);
        }).join(",\n            ")}
        ])
        ${c}.instance = this;
    }
}`;
    }
}
exports.TableDataDB = TableDataDB;
TableDataDB.all_avail = [];
TableDataDB.all_instances = {};
const SystemTable = [
    new sharedlibrary_1.ColumnString("id", "string", 128, true),
];
const AuditRecordTable = [
    new sharedlibrary_1.ColumnDate("CreationTime", false),
    new sharedlibrary_1.ColumnDate("UpdateTime", false),
    new sharedlibrary_1.ColumnString("CreatedBy", "string", 128, false),
    new sharedlibrary_1.ColumnString("UpdatedBy", "string", 128, false)
];
function mergeColumn(src, ...target) {
    target.forEach(xy => {
        xy.forEach(x => {
            if (src.filter(s => x.name === s.name).length === 0)
                src.push(x);
        });
    });
    return src;
}
class SystemDataTable extends TableDataDB {
    constructor(broadcast, driver, table, schema, isView, Register, columns) {
        super(driver, table, schema, isView, Register, mergeColumn(columns, AuditRecordTable, SystemTable));
        this.broadcast = broadcast;
    }
    get eventId() { return this.schema + ":" + this.table; }
    get TableType() { return "SYSTEM"; }
    ;
    insert(...data) {
        return new Promise((Res, j) => {
            if (data.filter(x => x.id.startsWith("@")).length)
                return j(new Error("ID cannot start with @"));
            const m = data.map(x => Object.assign(x, { CreationTime: new Date(), CreatedBy: "System", UpdatedBy: null, UpdateTime: null }));
            super.insert(...m).then(ok => {
                if (ok && data.length)
                    this.broadcast(sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_EVENT, this.eventId, data.reduce((p, c) => { p[`${c.id}`] = "insert"; return p; }, {}), new Date(), [sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE]);
                Res(ok);
            }).catch(j);
        });
    }
    __update(insert, ...data) {
        return new Promise((res, rej) => {
            const m = data.map(x => Object.assign(x, { UpdatedBy: "System", UpdateTime: new Date() }));
            super.__update(insert, ...m).then((ok) => {
                if (ok.length)
                    this.broadcast(sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_EVENT, this.eventId, data.reduce((p, c) => { p[`${c.id}`] = "update"; return p; }, {}), new Date(), [sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE]);
                res(ok);
            }).catch(rej);
        });
    }
    removeByCriteria(criter) {
        return new Promise((res, rej) => {
            super.removeByCriteria(criter).then((a) => {
                if (a.length)
                    this.broadcast(sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_EVENT, this.eventId, a.reduce((p, c) => { p[`${c.id}`] = "delete"; return p; }, {}), new Date(), [sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE]);
                res(a);
            }).catch(rej);
        });
    }
}
exports.SystemDataTable = SystemDataTable;
class CustomTable extends TableDataDB {
    constructor(driver, table, schema, isView, register, columns) {
        super(driver, `${table}`, `${schema}`, isView, register, columns);
    }
}
exports.CustomTable = CustomTable;
