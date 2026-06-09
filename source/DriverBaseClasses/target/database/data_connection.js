"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DbConnection = void 0;
exports.generateStatement = generateStatement;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const crypto_1 = require("crypto");
const logger = (0, sharedlibrary_1.getLog)();
function cb(s) {
    return `"${s}"`;
}
function get_filter(c, _seq, column) {
    const _c = column || cb;
    if ((0, sharedlibrary_1.isGroupFilter)(c)) {
        var te = c.doc;
        var o = te.map(v => {
            return get_filter(v, _seq, column);
        });
        return {
            filter: o.map(x => x.filter).join(` ${c.key === "$and" ? "and" : "or"} `),
            seq: _seq
        };
    }
    else {
        var x = sharedlibrary_1.COMPARE_OPERATOR.filter(op => { var _a; return op[0] == ((_a = c === null || c === void 0 ? void 0 : c.doc) === null || _a === void 0 ? void 0 : _a.key); });
        if (c.doc.doc === null) {
            return {
                filter: `${_c(c.key)} is null`, seq: _seq
            };
        }
        return {
            filter: `(${_c(c.key)} ${x[0][1]} ${_seq.process(c.doc.doc)})`,
            seq: _seq
        };
    }
}
function generateStatement(criteria, seq, column) {
    var _a;
    var filter = ((_a = criteria.criteria) === null || _a === void 0 ? void 0 : _a.key) ? get_filter(criteria.criteria, seq) : undefined;
    var ordder = criteria.order ? ` order by "${criteria.order.field}" ${criteria.order.ascending ? "asc" : "desc"}` : undefined;
    return { filter: filter === null || filter === void 0 ? void 0 : filter.filter, order: ordder, sequence: seq };
}
class DbConnection {
    get SessionID() { return this.__tag; }
    callback(s) { return this.driver.callback(s); }
    sequence() { return this.driver.sequence(); }
    tableName(schema, name) {
        return this.driver.table(schema, name);
    }
    get Config() { return this._config; }
    constructor(name, driver, config, noRegister) {
        this.__tag = null;
        if ((name === null || name === void 0 ? void 0 : name.length) && DbConnection.connections[name] && !noRegister)
            throw new Error("Database connection already exist !");
        this._config = config;
        this._name = name;
        this.driver = driver;
        if (name.length && !noRegister)
            DbConnection.connections[name] = this;
    }
    get name() { return this._name; }
    insert(entity, ...data) { return Promise.resolve(false); }
    updateByCriteria(entity, data, criteria) { return Promise.resolve(null); }
    removeByCriteria(entity, criteria) { return Promise.resolve(null); }
    transact() {
        throw new Error("Method not implemented.");
    }
    commit(trans) {
        throw new Error("Method not implemented.");
    }
    rollback(trans) {
        throw new Error("Method not implemented.");
    }
    connect(label) {
        const y = this.clone();
        const yy = (label || (0, crypto_1.randomUUID)()) + "-" + new Date().getTime();
        y.__tag = yy;
        return new Promise((res, rej) => {
            y._connect().then(ok => {
                DbConnection.__flag[yy];
                if (ok) {
                    return res(y);
                }
                y.close().finally(() => {
                    rej("error");
                });
            }).catch(ex => {
                logger.error(ex);
                rej(ex);
            });
        });
    }
    close(label) {
        delete DbConnection.__flag[this.__tag || ""];
        this.__tag = this.__tag + "_closed";
        return this._close();
    }
    update(entity, data, ...id) {
        const cr = entity.columns.filter(x => x.isPK).map((c, i) => {
            return { key: c.name, doc: { key: "$eq", doc: id[i] } };
        });
        const a = cr.length < 2 ? cr[0] : { key: "$and", doc: cr };
        return this.updateByCriteria(entity, data, a);
    }
    remove(entity, ...id) {
        const cr = entity.columns.filter(x => x.isPK).map((c, i) => {
            return { key: c.name, doc: { key: "$eq", doc: id[i] } };
        });
        const a = cr.length < 2 ? cr[0] : { key: "$and", doc: cr };
        return this.removeByCriteria(entity, a);
    }
    count(table, _criteria) {
        const criteria = _criteria || {};
        var stmt = `from ${table}`;
        var cr = generateStatement(criteria, this.sequence(), this.callback);
        if (cr.filter) {
            stmt = stmt + " where " + cr.filter;
        }
        return new Promise((R, J) => {
            this.raw_search("select count(*)" + stmt, cr.sequence).then(ycount1 => {
                const ycount = ycount1 === null || ycount1 === void 0 ? void 0 : ycount1.data;
                if (!ycount)
                    return J("ERROR QUERY COUNT");
                const count = ycount.length === 0 ? [{ cnt: 0 }] : ycount;
                R(((Object.values(count[0]) || [])[0]) || 0);
            });
        });
    }
    find_by_id(columns, keys) {
        const k = columns.filter(k => k.PK);
        if (k.length != keys.length || k.length == 0)
            throw "invalid keys criteria";
        if (k.length == 1) {
            return { key: k[0].name, doc: { key: "$eq", doc: keys[0] } };
        }
        return { key: "$and", doc: k.map((c, i) => { return { key: c.name, doc: { key: "$eq", doc: keys[i] } }; }) };
    }
}
exports.DbConnection = DbConnection;
DbConnection.SYSTEM_CONNECT = null;
DbConnection.__flag = {};
DbConnection.connections = {};
