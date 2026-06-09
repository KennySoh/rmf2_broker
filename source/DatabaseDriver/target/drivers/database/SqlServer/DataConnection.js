"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseConnection = void 0;
const tedious_1 = require("tedious");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const utility_1 = require("./utility");
const drivers_1 = require("@rmf/drivers");
const drivers_2 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
class DatabaseConnection extends drivers_1.DbConnection {
    dispose() {
        return Promise.resolve();
    }
    get type() {
        return "SQL Server";
    }
    clone() {
        return new DatabaseConnection(this.name, this.driver, this._config, true);
    }
    raw_search(statement, seq) {
        return new Promise((resolve, reject) => {
            var _a;
            if (!this.connection)
                return reject("DB_CONNECT_ERROR - DATA_BASE_ERROR");
            try {
                var ret = { data: [], count: 0 };
                var req = new tedious_1.Request(statement, (err, count, rows) => {
                    err && logger.error(err);
                    ret.count = count === undefined ? -1 : count;
                });
                (0, utility_1.get_param)(req, seq, []);
                const y = [];
                req.on("error", e => {
                    e && logger.error(e);
                });
                req.on('row', function (columns) {
                    var t = {};
                    if (y.length === 0)
                        y.push(...columns.map((c) => ({ name: c.metadata.colName, type: (0, utility_1.Convert)(`${c.metadata.type.name}`), len: c.metadata.dataLength || undefined })));
                    columns.forEach(function (column) {
                        if (column.value === null) {
                            t[column.metadata.colName] = null;
                        }
                        else {
                            const v = Buffer.isBuffer(column.value) ? "0x" + column.value.toString("hex") : column.value;
                            t[column.metadata.colName] = v;
                        }
                    });
                    ret.data.push(t);
                });
                req.on("requestCompleted", () => {
                    resolve({
                        data: ret.data,
                        column: y
                    });
                });
                (_a = this.connection) === null || _a === void 0 ? void 0 : _a.execSql(req);
            }
            catch (ex) {
                return reject("INVALID_FORMAT, SQL parse error");
            }
        });
    }
    get connection() {
        if (this._conn)
            return this._conn;
        throw new Error("not connected");
    }
    _connect() {
        const config = this._config;
        const conn = new tedious_1.Connection({
            server: config.host, authentication: { type: "default", options: { userName: config.userName, password: config.password } },
            options: {
                trustServerCertificate: true,
                database: config.database
            }
        });
        return new Promise(res => {
            conn.connect((err) => {
                err && logger.error(err, JSON.stringify(config, undefined, "  "));
                if (!err)
                    this._conn = conn;
                res(!err);
            });
        });
    }
    _close() {
        var _a;
        (_a = this.connection) === null || _a === void 0 ? void 0 : _a.close();
        return Promise.resolve();
    }
    transact() {
        return new Promise((res, rej) => {
            this.connection.beginTransaction((err => {
                err ? res(new drivers_2.DbTransact()) : rej(new Error("unable to transact"));
            }));
        });
    }
    commit(trans) {
        return new Promise((res) => {
            this.connection.commitTransaction(err => {
                res(!err);
            });
        });
    }
    rollback(trans) {
        return new Promise((res) => {
            this.connection.rollbackTransaction(err => {
                res(!err);
            });
        });
    }
    constructor(name, driver, config, no) {
        super(name, driver, config, no);
        this._config = config;
    }
    read(entity, criteria) {
        const tableName = `[${entity.schema}].[${entity.table}]`;
        return new Promise(res => {
            this.count(tableName, criteria).then(count => {
                var stmt = "select " + entity.columns.map(x => this.callback ? this.callback(x.name) : x.name).join(",") + ` from ${tableName}`;
                var cr = (0, drivers_1.generateStatement)(criteria, this.sequence());
                if (cr.filter) {
                    stmt = stmt + " where " + cr.filter;
                }
                if (cr.order)
                    stmt = stmt + " " + cr.order;
                if (criteria.pagination) {
                    const mn = Math.max(criteria.pagination.current_page, 0) * criteria.pagination.page_size;
                    const mx = mn + criteria.pagination.page_size;
                    if (!cr.order) {
                        stmt = stmt + " order by [" + entity.columns[0].name + "]";
                    }
                    stmt = stmt + ` offset ${mn} rows fetch next ${Math.max(mx - mn, 1)} rows only`;
                }
                this.raw_search(stmt, cr.sequence).then(ret => {
                    const t = entity.columns.filter(c => c.type === "arrayModel" || c.type === "complex" || c.type === "complexModel" || c.type === "options");
                    ret === null || ret === void 0 ? void 0 : ret.data.forEach((x) => {
                        t.forEach(c => {
                            x[c.name] = x[c.name] ? JSON.parse(x[c.name]) : null;
                        });
                    });
                    res({ data: (ret === null || ret === void 0 ? void 0 : ret.data) || [], count });
                });
            });
        });
    }
    updateByCriteria(entity, data, criteria) {
        const table = this.tableName(entity.schema || "dbo", entity.table);
        var seq = this.sequence();
        const typ = [];
        const columns = entity.columns;
        var ks = Object.entries(data).filter(c => columns.findIndex(C => C.name === c[0]) >= 0);
        const vv = ks.map(k => {
            const y = columns.find(c => c.name === k[0]);
            var ke = ((0, sharedlibrary_1.isDictionary)(k[1]) || Array.isArray(k[1])) ? k[1].toString() : k[1];
            const ty = (y === null || y === void 0 ? void 0 : y.type) || "string";
            switch (ty) {
                case "options":
                case "dropdown":
                case "complex":
                case "complexModel":
                case "arrayModel":
                    typ.push("string");
                    break;
                case "file":
                    typ.push("string");
                    break;
                default: typ.push(ty);
            }
            return seq.process(ke === undefined ? null : ke);
        });
        var cr1 = (0, drivers_1.generateStatement)({ criteria: criteria }, seq);
        var oldData = [];
        return new Promise(res => {
            var seq1 = this.sequence();
            const cr = (0, drivers_1.generateStatement)({ criteria: criteria }, seq1);
            var query = `select ${columns.map(c => this.callback(c.name)).join(", ")} from ${table} where ${cr.filter}`;
            this.raw_search(query, seq1).then(o => {
                var _a;
                oldData.push(...(o === null || o === void 0 ? void 0 : o.data) || []);
                var stmt = `update ${table} set ${ks.map((c, i) => `"${c[0]}" = ${vv[i]}`).join(", ")} where ${cr1.filter}`;
                var req = new tedious_1.Request(stmt, (Err, da, data) => {
                });
                req.on("requestCompleted", () => {
                    res(oldData);
                });
                (0, utility_1.get_param)(req, seq, typ);
                (_a = this.connection) === null || _a === void 0 ? void 0 : _a.execSql(req);
            });
        });
    }
    insert(entity, ...data1) {
        const columns = entity.columns;
        const y = (0, sharedlibrary_1.sequential)(...data1.map(data => () => new Promise((res, rej) => {
            var _a;
            var ks = Object.entries(data).filter(c => columns.findIndex(d => d.name === c[0]) >= 0);
            var se = this.sequence();
            const typ = [];
            const pp = ks.map(k => {
                let m = k[1];
                if (m === undefined || m === null)
                    return se.process(null);
                ;
                const y = columns.find(c => c.name === k[0]);
                const ty = (y === null || y === void 0 ? void 0 : y.type) || "string";
                switch (ty) {
                    case "options":
                    case "dropdown":
                    case "complex":
                    case "complexModel":
                    case "arrayModel":
                        m = JSON.stringify(m);
                        typ.push("string");
                        break;
                    case "file":
                        typ.push("string");
                        break;
                    default: typ.push(ty);
                }
                if (m === null) {
                    return se.process(null);
                }
                if ((typeof m === "object" && !(m instanceof Date)) || Array.isArray(m)) {
                    return se.process(m.toString());
                }
                else {
                    return se.process(m);
                }
            });
            const sql = `INSERT INTO ${this.tableName(entity.schema || "", entity.table)} (${ks.map(c => this.callback(c[0])).join(", ")}) VALUES(${pp.filter(c => !!c).join(",")})`;
            var req = new tedious_1.Request(sql, (err, count, data) => {
                if (err) {
                    logger.error(err);
                    rej(err);
                }
            });
            var ret;
            req.on("requestCompleted", () => {
                res(true);
            });
            req.on("error", (e) => {
                logger.error(e);
                rej(e);
            });
            (0, utility_1.get_param)(req, se, typ);
            (_a = this.connection) === null || _a === void 0 ? void 0 : _a.execSql(req);
        })));
        return new Promise((x, e) => {
            y.then(() => {
                x(true);
            }).catch(ex => {
                e(ex);
            });
        });
    }
    removeByCriteria(entity, criteria) {
        const table = this.tableName(entity.schema || "dbo", entity.table);
        var stmt = `from ${table}`;
        var cr = (0, drivers_1.generateStatement)({ criteria: criteria }, this.sequence(), this.callback);
        if (cr.filter) {
            stmt = stmt + " where " + cr.filter;
        }
        const columns = entity.columns;
        return new Promise(res => {
            this.raw_search(`select ${columns.map(c => `"${c.name}"`).join(", ")} ${stmt}`, cr.sequence).then(o => {
                var _a;
                var del = `delete from ${table} where ${cr.filter || "1=1"}`;
                var req = new tedious_1.Request(del, (err, rw, data) => {
                });
                (0, utility_1.get_param)(req, cr.sequence, []);
                req.on("requestCompleted", () => {
                    res(((o === null || o === void 0 ? void 0 : o.data) || []));
                });
                req.on("error", (r) => {
                    r && logger.error(r);
                    res(null);
                });
                (_a = this.connection) === null || _a === void 0 ? void 0 : _a.execSql(req);
            });
        });
    }
}
exports.DatabaseConnection = DatabaseConnection;
