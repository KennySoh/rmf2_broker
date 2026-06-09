"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseConnection = void 0;
const mongodb_1 = require("mongodb");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const path_1 = __importDefault(require("path"));
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
function preg_quote(str, delimiter = null) {
    return (str + '').replace(new RegExp('[.\\\\+*?\\[\\^\\]$(){}=!<>|:\\' + (delimiter || '') + '-]', 'g'), '\\$&');
}
function globStringToRegex(str) {
    return new RegExp(preg_quote(str).replace(/\\\*/g, '.*').replace(/\\\?/g, '.'), 'g');
}
function search(name, columns, criteria) {
    if (!criteria)
        return undefined;
    if (Array.isArray(criteria.doc)) {
        const fss = criteria.doc.map(crs => search(name, columns, crs)).reduce((p, c) => {
            if (c)
                p.push(c);
            return p;
        }, []);
        var a = fss.length == 1 ? fss[0] : {};
        if (fss.length > 1) {
            a[criteria.key] = fss;
        }
        return a;
    }
    var sa = {};
    var op = {};
    if (criteria.doc.key == "$like") {
        sa[criteria.key] = globStringToRegex((criteria.doc.doc || "").toString());
        return sa;
    }
    else {
        op[criteria.doc.key] = criteria.doc.doc;
    }
    sa[criteria.key] = op;
    return sa;
}
function callback(cursor, order, pagination, count = -1) {
    if (order) {
        var t = `{"${order.field}":${order.ascending ? 1 : -1}}`;
        var o = JSON.parse(t);
        cursor = cursor.sort(o);
    }
    if (pagination) {
        const start = (pagination.current_page) * pagination.page_size;
        cursor = cursor.skip(Math.max(start, 0)).limit(Math.max(1, pagination.page_size));
    }
    return new Promise(resolve => {
        cursor.toArray().then(val => {
            val.forEach(c => {
                Object.entries(c).forEach(x => {
                    if (x[1] instanceof mongodb_1.Binary) {
                        c[x[0]] = x[1].buffer.toString();
                    }
                });
            });
            resolve({
                data: val,
                count: count < 0 ? val.length : count
            });
        });
    });
}
function internal(criteria) {
    if (Array.isArray(criteria.doc)) {
        var temp = criteria.doc.map(l => { return internal(l); });
        var t = {};
        t[criteria.key] = temp;
        return t;
    }
    else {
        var bs = {};
        var op = {};
        op[criteria.doc.key] = criteria.doc.doc;
        bs[criteria.key] = op;
        return bs;
    }
    return {};
}
function emptyString(s) {
    if (s === null || s === undefined || s.length === 0)
        return true;
    return false;
}
class DatabaseConnection extends drivers_1.DbConnection {
    get type() {
        return "mongodb";
    }
    clone() {
        return new DatabaseConnection(this.name, this.driver, this._config, true);
    }
    read(entity, criteria) {
        return new Promise((res, rej) => {
            var _a;
            //const tableName=`"${entity.schema}"."${entity.table}"`;
            const collection = (_a = this.database) === null || _a === void 0 ? void 0 : _a.collection(entity.table);
            if (!collection)
                return rej();
            const _criteria = (criteria ? search(entity.table, entity.columns, criteria.criteria) : {}) || {};
            const cursor = collection.find(_criteria);
            if (criteria && criteria.pagination) {
                this.count(entity.table, criteria).then(count => {
                    return callback(cursor, criteria.order || undefined, criteria.pagination || undefined, count).then(data => {
                        res(data);
                    }).catch(err => {
                        logger.error(err);
                        rej("ERROR");
                    });
                });
            }
            else {
                return callback(cursor, (criteria === null || criteria === void 0 ? void 0 : criteria.order) || undefined, (criteria === null || criteria === void 0 ? void 0 : criteria.pagination) || undefined, -1).then(data => {
                    res(data);
                }).catch(err => {
                    logger.error(err);
                    rej(err);
                });
            }
        });
    }
    dispose() {
        return this.close();
    }
    constructor(name, driver, config, noRegister) {
        var _a, _b, _c;
        super(name, driver, config, noRegister);
        const user = config["authuser"] || undefined, pwd = config["authpassword"] || undefined;
        const P = path_1.default.join("database", name);
        const options = {
            auth: (user === null || user === void 0 ? void 0 : user.length) && (pwd === null || pwd === void 0 ? void 0 : pwd.length) ? { username: user, password: pwd } : undefined,
            authMechanism: ((_a = config.authMechanism) === null || _a === void 0 ? void 0 : _a.length) ? config.authMechanism : undefined,
            tls: emptyString(config.TLSCAFile) ? undefined : true,
            tlsAllowInvalidCertificates: true,
            tlsAllowInvalidHostnames: config.allowInvalidHost,
            tlsCAFile: emptyString(config.TLSCAFile) ? undefined : path_1.default.join(P, "TLSCAFile.orig"),
            tlsCertificateKeyFile: emptyString(config.tlsCertificateKeyFile) ? undefined : path_1.default.join(P, "tlsCertificateKeyFile.orig"),
            tlsCertificateKeyFilePassword: emptyString(config.tlsCertificateKeyFile) ? undefined : (config.tlsCertificateKeyFilePassword || undefined),
            authSource: ((_b = config.authSource) === null || _b === void 0 ? void 0 : _b.length) ? config.authSource : undefined,
            connectTimeoutMS: 5000,
            serverSelectionTimeoutMS: 5000,
        };
        try {
            const url = (((_c = config.protocol) === null || _c === void 0 ? void 0 : _c.length) ? "mongodb+srv://" : "mongodb://") + config.host + ":" + (config.port || 27017);
            this.client = new mongodb_1.MongoClient(url, options);
        }
        catch (ex) {
            logger.error(ex);
        }
    }
    tables() {
        return new Promise(res => {
            var _a;
            (_a = this.database) === null || _a === void 0 ? void 0 : _a.collections().then(cols => {
                res(cols.map(c => c.collectionName));
            });
        });
    }
    schema(schema, table) {
        return new Promise(res => {
            this.__query(table, [], { pagination: { current_page: 0, page_size: 100 } }).then(ret => {
                if (ret === null || ret.count <= 0)
                    return res({ pks: ["_id"], columns: [] });
                const o = ret.data.reduce((p, c) => {
                    return Object.entries(c).reduce((p, c) => {
                        var _a;
                        if (p[c[0]])
                            return p;
                        if (c[1] === null || c[1] === undefined)
                            return p;
                        if (Array.isArray(c[1])) {
                            if (c[1][0] === undefined) {
                                p[c[0]] = ["arrayobj", 0];
                                return p;
                            }
                            if (typeof c[1][0] === "object") {
                                p[c[0]] = ["arrayobj", 0];
                                return p;
                            }
                            p[c[0]] = ["arraystr", 0];
                            return p;
                        }
                        var ct = typeof c[1];
                        if (c[1] instanceof Date) {
                            p[c[0]] = ["date", 0];
                            return p;
                        }
                        if (c[1] instanceof mongodb_1.Binary) {
                            p[c[0]] = ["string", 0];
                            return p;
                        }
                        if (ct === "function" || ct === "symbol" || ct === "undefined") {
                            return p;
                        }
                        if (ct === "object") {
                            p[c[0]] = ["object", 0];
                            return p;
                        }
                        var t = ct === "bigint" ? "integer" : ct;
                        if (t === "number" && Number.isInteger(c[1]))
                            t = "integer";
                        p[c[0]] = [t, Math.max(t === "string" ? `${c[1]}`.length : 0, ((_a = p[c[0]]) === null || _a === void 0 ? void 0 : _a[1]) || 0)];
                        return p;
                    }, p);
                }, {});
                res({
                    columns: Object.entries(o).map(c => { var _a, _b; return ({ name: c[0], type: ((_a = c[1]) === null || _a === void 0 ? void 0 : _a[0]) || "string", len: (_b = c[1]) === null || _b === void 0 ? void 0 : _b[1] }); }),
                    pks: ["_id"]
                });
            }).catch(ex => {
                logger.error(ex);
                res({
                    columns: [], pks: []
                });
            });
        });
    }
    _connect() {
        const config = this.Config;
        return new Promise((resolve, reject) => {
            if (this.client == null)
                return reject("Unable to connect MongoDB");
            this.client.connect().then(() => {
                var _a;
                this.database = (_a = this.client) === null || _a === void 0 ? void 0 : _a.db(Array.isArray(config.database) ? config.database[0] : config.database);
                resolve(true);
            }).catch(err => {
                logger.error(err);
                resolve(false);
            });
        });
    }
    _close() {
        return this.client.close(true);
    }
    count(table, criteria, col) {
        return new Promise(res => {
            if (!this.database)
                return res(-1);
            const collection = col && this.database.collection(table);
            if (!collection)
                return res(-1);
            const _criteria = (criteria ? search(table, [], criteria.criteria) : {}) || {};
            collection.countDocuments(_criteria).then(v => {
                res(v);
            });
        });
    }
    __query(table, columns, criteria) {
        if (!this.database)
            return Promise.resolve(null);
        const collection = this.database.collection(table);
        const _criteria = (criteria ? search(table, columns, criteria.criteria) : {}) || {};
        const cursor = collection.find(_criteria);
        return new Promise((resolve, reject) => {
            if (criteria && criteria.pagination) {
                this.count(table, criteria, collection).then(count => {
                    return callback(cursor, criteria.order || undefined, criteria.pagination || undefined, count).then(data => {
                        resolve(data);
                    }).catch(err => {
                        logger.error(err);
                        reject(err);
                    });
                }).catch((err) => {
                    logger.error(err);
                    reject(err);
                });
            }
            else {
                return callback(cursor, (criteria === null || criteria === void 0 ? void 0 : criteria.order) || undefined, (criteria === null || criteria === void 0 ? void 0 : criteria.pagination) || undefined, -1).then(data => {
                    resolve(data);
                }).catch(err => {
                    logger.error(err);
                    reject(err);
                });
            }
        });
    }
    insert(entity, ...data1) {
        if (!this.database)
            return Promise.resolve(false);
        const collection = this.database.collection(entity.table);
        data1.forEach((x) => {
            x._id = entity.columns.filter(x => x.isPK).map(k => {
                return x[k.name];
            }).join("\t");
        });
        return new Promise((resolve) => {
            collection.insertMany(data1).then(() => {
                resolve(true);
            }).catch((ex) => {
                logger.error(ex);
                resolve(false);
            });
        });
    }
    updateByCriteria(entity, data, criteria) {
        return new Promise(res => {
            this.__update(entity.table, entity.columns, data, criteria).then(x => {
                res(x);
            });
        });
    }
    removeByCriteria(entity, criteria) {
        return new Promise(res => {
            this.reemove(entity.table, entity.columns, criteria).then(x => {
                res(x);
            });
        });
    }
    __update(table, columns, data, keys) {
        if (!this.database)
            return Promise.resolve(null);
        const collection = this.database.collection(table);
        const cr = search(table, columns, Array.isArray(keys) ? this.find_by_id(columns, keys) : keys);
        if (cr === undefined)
            return Promise.resolve(null);
        const red = columns.reduce((p, c) => {
            if (data[c.name] !== undefined) {
                p[c.name] = data[c.name];
            }
            return p;
        }, {});
        delete red._id;
        return new Promise(resolve => {
            collection.updateMany(cr, { "$set": red }).then((ret) => {
                resolve([red]);
            }).catch(ex => {
                resolve(null);
            });
        });
    }
    reemove(table, columns, criteria) {
        if (!this.database)
            return Promise.resolve(null);
        const collection = this.database.collection(table);
        if (criteria === 'flushed') {
            return new Promise(r => {
                collection.deleteMany({}).finally(() => r([]));
            });
        }
        var CR = search(table, columns, Array.isArray(criteria) ? this.find_by_id(columns, criteria) : criteria);
        if (CR === undefined)
            return Promise.resolve(null);
        var TCR = CR;
        return new Promise(resolve => {
            callback(collection.find(TCR), undefined, undefined, -1).then(ret => {
                collection.deleteMany(TCR).then(() => {
                    resolve(ret.data);
                }).catch(() => {
                    resolve([]);
                });
            });
        });
    }
    create(table, columns, isContinue) {
        if (!this.database)
            return Promise.reject("database collection not found");
        if (isContinue)
            return Promise.resolve(false);
        var db = this.database;
        return new Promise((resolve, reject) => {
            db.listCollections({ name: table }).toArray().then(c => {
                if (c.length > 0) {
                    return reject("INSTANCE ALREADY_EXIST-DATA_BASE_ERROR-unable to create new table");
                }
                resolve(true);
            });
        });
    }
    raw_search(statement, seq) {
        return new Promise((resolve, reject) => {
            if (!this.client || !this.database)
                return reject("DB_CONNECT_ERROR - DATA_BASE_ERROR");
            var database = this.database;
            if (!this.database)
                return Promise.resolve(null);
            try {
                var config = (0, drivers_1.parseStatement)(statement);
                var filter = {};
                if (config[1].criteria) {
                    filter = internal(config[1].criteria);
                }
                var opt = { limit: undefined, sort: undefined };
                if (config[1].order) {
                    opt.sort = [[config[1].order.field, config[1].order.ascending ? 1 : -1]];
                }
                if (config[1].pagination) {
                    opt.limit = config[1].pagination.page_size;
                }
                database.collection(config[0]).find(filter, opt).toArray().then(data => {
                    var _a;
                    const x = [...data.slice(0, 5), ...data.slice(-5)];
                    const cols = x.reduce((p, c) => {
                        return Object.entries(c).reduce((a, b) => {
                            if (b[1] === null || b[1] === undefined)
                                return a;
                            if (Array.isArray(b[1])) {
                                if (b[1][0])
                                    switch (typeof b[1][0]) {
                                        case "string":
                                            a[b[0]] = "arraystr";
                                            return a;
                                        case "object":
                                            a[b[0]] = "arrayobj";
                                            return a;
                                        default: throw new Error("rmf_db only support string or object in array");
                                    }
                            }
                            if (b[1] instanceof Date) {
                                a[b[0]] = "date";
                                return a;
                            }
                            switch (typeof b[1]) {
                                case "bigint": {
                                    a[b[0]] = "integer";
                                    return a;
                                }
                                case "object": {
                                    a[b[0]] = "object";
                                    return a;
                                }
                                case "function":
                                case "symbol":
                                    {
                                        a[b[0]] = "string";
                                        return a;
                                    }
                                    ;
                                case "boolean":
                                    {
                                        a[b[0]] = "boolean";
                                        return a;
                                    }
                                    ;
                                case "number":
                                    {
                                        a[b[0]] = "number";
                                        return a;
                                    }
                                    ;
                                case "string":
                                    {
                                        a[b[0]] = "string";
                                        return a;
                                    }
                                    ;
                            }
                            return a;
                        }, p);
                    }, {});
                    if ((_a = config[2]) === null || _a === void 0 ? void 0 : _a.length) {
                        const c = config[2];
                        data = (data || []).map(x => {
                            return c.reduce((p, c) => {
                                p[c.name || c.id] = x[c.id];
                                return p;
                            }, {});
                        });
                    }
                    resolve({
                        data: data || [], column: Object.entries(cols).map(x => {
                            const y = x[1];
                            switch (y) {
                                case "arrayobj": return { name: x[0], type: "array", subtype: "object" };
                                case "arraystr": return { name: x[0], type: "array", subtype: "string" };
                                default: return { name: x[0], type: y };
                            }
                        })
                    });
                }).catch((err) => {
                    reject("Invalid SQL\n" + err);
                });
            }
            catch (ex) {
                return reject(("INVALID_FORMAT, SQL parse error\n" + ex + "\n" + statement));
            }
        });
    }
}
exports.DatabaseConnection = DatabaseConnection;
