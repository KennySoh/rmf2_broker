"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseConnection = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const pg_1 = require("pg");
const utility_1 = require("./utility");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
pg_1.types.setTypeParser(1700, parseFloat);
pg_1.types.setTypeParser(1042, (s) => s.trimEnd());
function get_filter(c, seq) {
    if ((0, sharedlibrary_1.isGroupFilter)(c)) {
        var te = c.doc;
        var qr = "";
        var o = te.map(v => {
            return get_filter(v, seq);
        });
        return {
            filter: o.map(x => x.filter).join(` ${c.key === "$and" ? "and" : "or"} `),
            seq: seq
        };
    }
    else {
        var x = sharedlibrary_1.COMPARE_OPERATOR.filter(op => { var _a; return op[0] == ((_a = c === null || c === void 0 ? void 0 : c.doc) === null || _a === void 0 ? void 0 : _a.key); });
        return {
            filter: `("${c.key}" ${x[0][1]} ${seq.process(c.doc.doc)})`,
            seq: seq
        };
    }
}
function generateStatement(criteria, _seq) {
    var _a;
    var seq = _seq || new drivers_1.NumberSequence();
    var filter = ((_a = criteria.criteria) === null || _a === void 0 ? void 0 : _a.key) ? get_filter(criteria.criteria, seq) : undefined;
    var ordder = criteria.order ? ` order by "${criteria.order.field}" ${criteria.order.ascending ? "asc" : "desc"}` : undefined;
    return { filter: filter === null || filter === void 0 ? void 0 : filter.filter, order: ordder, sequence: seq };
}
class DatabaseConnection extends drivers_1.DbConnection {
    dispose() {
        return Promise.resolve();
    }
    get type() {
        return "Postgres";
    }
    constructor(name, driver, config, noRegister) {
        super(name, driver, config, noRegister);
        this._config = config;
    }
    read(entity, criteria) {
        const tableName = `"${entity.schema}"."${entity.table}"`;
        return new Promise(res => {
            this.count(tableName, criteria).then(count => {
                var stmt = "select " + entity.columns.map(x => this.callback ? this.callback(x.name) : x.name).join(",") + ` from ${tableName}`;
                const seq = this.sequence();
                var cr = generateStatement(criteria, seq);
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
                            x[c.name] = x[c.name] ? (typeof x[c.name] === "string" ? JSON.parse(x[c.name]) : x[c.name]) : null;
                        });
                    });
                    res({ data: (ret === null || ret === void 0 ? void 0 : ret.data) || [], count });
                });
            });
        });
    }
    raw_search(statement, seq) {
        return new Promise((resolve, reject) => {
            if (!this.client)
                return reject("DB_CONNECT_ERROR - DATA_BASE_ERROR");
            try {
                this.client.query(statement, seq.parameters.map(c => c.value), (err, x) => {
                    if (err)
                        return reject(err);
                    try {
                        const y = (x.fields || []).map(k => {
                            const tt = (0, utility_1.convert)(k.dataTypeID);
                            return {
                                name: k.name, type: tt, typeId: k.dataTypeID,
                                len: tt === "string" ? Math.max(128, ...x.rows.map(e => `${e[k.name]}`.length)) : undefined
                            };
                        });
                        resolve({
                            data: x.rows, column: y
                        });
                    }
                    catch (ex) {
                        reject(ex);
                    }
                });
            }
            catch (ex) {
                return reject("INVALID_FORMAT, SQL parse error");
            }
        });
    }
    insert(entity, ...data1) {
        const columns = entity.columns;
        const y = (0, sharedlibrary_1.sequential)(...data1.map(data => () => new Promise((res, rej) => {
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
                    case "complex": //m=JSON.stringify(m); typ.push("string"); break;
                    case "complexModel":
                    case "arrayModel": //typ.push("string"); m = m===null ? m : JSON.stringify(m); break;
                        typ.push("object");
                        break;
                    case "file":
                        typ.push("string");
                        break;
                    default: typ.push(ty);
                }
                if (m === null) {
                    return se.process(null);
                }
                return se.process(m);
            });
            const sql = `INSERT INTO ${this.tableName(entity.schema || "", entity.table)} (${ks.map(c => this.callback(c[0])).join(", ")}) VALUES(${pp.filter(c => !!c).join(",")})`;
            this.client.query(sql, se.parameters.map(x => x.value)).then((e) => {
                res();
            });
        })));
        return new Promise((x, e) => {
            y.then(() => {
                x(true);
            }).catch(ex => {
                e(ex);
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
            var ke = k[1]; // (isDictionary(k[1]) || Array.isArray(k[1]))?JSON.stringify(k[1]):k[1];
            const ty = (y === null || y === void 0 ? void 0 : y.type) || "string";
            switch (ty) {
                case "options":
                case "dropdown":
                case "complex":
                case "complexModel":
                case "arrayModel":
                    typ.push("object");
                    break;
                case "file":
                    typ.push("string");
                    break;
                default: typ.push(ty);
            }
            return seq.process(ke === undefined ? null : ke);
        });
        var cr1 = generateStatement({ criteria: criteria }, seq);
        var oldData = [];
        return new Promise(res => {
            var seq1 = this.sequence();
            const cr = generateStatement({ criteria: criteria }, seq1);
            var query = `select ${columns.map(c => this.callback(c.name)).join(", ")} from ${table} where ${cr.filter}`;
            this.raw_search(query, seq1).then(o => {
                oldData.push(...(o === null || o === void 0 ? void 0 : o.data) || []);
                var stmt = `update ${table} set ${ks.map((c, i) => `"${c[0]}" = ${vv[i]}`).join(", ")} where ${cr1.filter}`;
                this.raw_search(stmt, cr1.sequence).then(a => {
                    res((o === null || o === void 0 ? void 0 : o.data) || []);
                });
            });
        });
    }
    removeByCriteria(entity, criteria) {
        const table = this.tableName(entity.schema || "dbo", entity.table);
        var stmt = `from ${table}`;
        var cr = generateStatement({ criteria: criteria }, this.sequence());
        if (cr.filter) {
            stmt = stmt + " where " + cr.filter;
        }
        const columns = entity.columns;
        return new Promise(res => {
            this.raw_search(`select ${columns.map(c => `"${c.name}"`).join(", ")} ${stmt}`, cr.sequence).then(o => {
                const sql = `delete from ${table} where ${cr.filter || "1=1"}`;
                this.client.query(sql, cr.sequence.parameters.map(x => x.value)).then((e) => {
                    e && logger.error(e);
                    res((o === null || o === void 0 ? void 0 : o.data) || null);
                });
            });
        });
    }
    transact() {
        throw new Error("Method not implemented.");
    }
    commit(trans) {
        throw new Error("Method not implemented.");
    }
    rollback(trans) {
        throw new Error("Method not implemented.");
    }
    _connect() {
        var t = false;
        return new Promise(res => {
            try {
                const config = this._config;
                this.client = new pg_1.Client({
                    host: config.host,
                    user: config.userName || "postgres",
                    password: config.password,
                    database: config.database,
                    port: config.port || 5432
                });
                this.client.on("error", (ex) => {
                    logger.error("ERROR POSTGRES CAUGHT");
                });
                this.client.connect(err => {
                    err && logger.error(err);
                    res(!err);
                });
            }
            catch (ex) {
                logger.error(ex);
                if (!t)
                    res(false);
                t = true;
            }
        });
    }
    _close() {
        return new Promise(Res => {
            try {
                this.client.end(() => {
                    Res();
                });
            }
            catch (ex) {
                logger.error(ex);
                Res();
            }
        });
    }
    clone() {
        const x = new DatabaseConnection(this.name, this.driver, this._config, true);
        return x;
    }
}
exports.DatabaseConnection = DatabaseConnection;
