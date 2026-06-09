"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports._QueryData = _QueryData;
const drivers_1 = require("@rmf/drivers");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const system_1 = require("../entities/system");
const logger = (0, sharedlibrary_1.getLog)();
function GetTable(connStr, schema, table) {
    const _conn = drivers_1.DbConnection.connections[connStr];
    const t = _conn.driver.table(schema, table);
    return new Promise((res, rej) => {
        _conn.connect().then((conn) => {
            conn.raw_search("select * from " + t, new drivers_1.NumberSequence()).then(x => {
                conn.close().finally(() => {
                    res(new drivers_1.CustomTable(connStr, table, schema, true, false, ((x === null || x === void 0 ? void 0 : x.column) || []).map(u => {
                        switch (u.type) {
                            case "boolean": return new sharedlibrary_1.ColumnBoolean(u.name, false);
                            case "date": return new sharedlibrary_1.ColumnDate(u.name);
                            case "integer": return new sharedlibrary_1.ColumnInteger(u.name);
                            case "number": return new sharedlibrary_1.ColumnFloat(u.name);
                            case "array": {
                                return new sharedlibrary_1.ColumnOptions(u.name, []);
                            }
                            case "object": return new sharedlibrary_1.ColumnComplex(u.name, []);
                        }
                        return new sharedlibrary_1.ColumnString(u.name, u.len ? "string" : "multiline", u.len);
                    })));
                });
            }).catch(rej);
        }).catch(rej);
    });
}
function CalSql(source) {
    return new Promise((res, rej) => {
        const _conn = drivers_1.DbConnection.connections[source.connection];
        _conn.connect().then(conn => {
            if (!conn)
                return rej("cannot get connection");
            conn.raw_search(source.sql, new drivers_1.NumberSequence()).then((data) => {
                res((data === null || data === void 0 ? void 0 : data.data) || []);
            });
        }).catch(() => {
            rej();
        });
    });
}
function CalQuery(source) {
    return new Promise((res, rej) => {
        try {
            (system_1.SavedQuery.instance || new system_1.SavedQuery(() => { })).read({ criteria: { key: "id", doc: { key: "$eq", doc: source } } }, undefined, true).then((d) => {
                const x = d.data[0];
                if (!x)
                    return rej("no query record");
                const param = (x.query);
                _QueryData(param).then((a) => {
                    res(a);
                }).catch(ex => {
                    logger.log(ex);
                    rej(ex);
                });
            }).catch(ex => {
                logger.error(ex);
                rej(ex);
            });
        }
        catch (ex) {
            logger.fatal(ex);
            rej(ex);
        }
    });
}
function CalSource(source) {
    return new Promise((res, rej) => {
        const _conn = drivers_1.DbConnection.connections[source.connection];
        const cg = _conn.Config;
        _conn.connect().then(conn => {
            if (!conn)
                return rej("cannot get connection " + JSON.stringify(cg) + "\t" + source.connection + ", [" + Object.keys(drivers_1.DbConnection.connections).join(",") + "]");
            //const y=TableDataDB.all_instances[source.connection]||{};
            const e = drivers_1.TableDataDB.all_avail.filter(x => x.driver === source.connection && x.schema === source.schema && x.table === source.table)[0];
            (e ? Promise.resolve(e) : GetTable(source.connection, source.schema, source.table)).then(table => {
                table.read(source.crteria || {}, source.newColumn).then(a => {
                    res(a.data);
                }).catch((ex) => {
                    logger.error(ex);
                    rej(ex);
                }).finally(() => {
                    conn.close().finally(() => { });
                });
            }).catch((ex) => {
                logger.error(ex);
                conn.close().finally(() => {
                    rej("unable to connect\t" + ex);
                });
            });
        }).catch(rej);
    });
}
function CalFilter(source, criteria, newColumn) {
    const d = [];
    const field = Object.entries(newColumn || {});
    const func = field.map(x => {
        if (x[1].startsWith("=")) {
            try {
                return [x[0], new Function("data", `return ${x[1].substring(1)}`)];
            }
            catch (ex) {
                return [x[0], () => x[1].substring(1)];
            }
        }
        else {
            return [x[0], () => x[1]];
        }
    });
    return new Promise((res, rej) => {
        source.then(d => {
            var _a;
            const cr = criteria.criteria;
            let o = cr ? d.filter(x => (0, sharedlibrary_1.get_filter)(cr, x)) : d;
            if ((_a = criteria.order) === null || _a === void 0 ? void 0 : _a.field) {
                const asc = criteria.order.ascending ? 1 : -1;
                const f = criteria.order.field;
                o = o.sort((a, b) => {
                    const x = a[f], y = b[f];
                    if (x === null)
                        return 1;
                    if (y === null)
                        return -1;
                    if ((0, sharedlibrary_1.isElement)(x) && (0, sharedlibrary_1.isElement)(y)) {
                        return x > y ? asc : -asc;
                    }
                    return 0;
                });
            }
            if (criteria.pagination) {
                const sz = criteria.pagination.page_size;
                const offset = sz * criteria.pagination.current_page;
                const last = offset + sz;
                o = o.slice(offset, last);
            }
            if (func.length) {
                o.forEach(d => {
                    func.forEach((x, i) => {
                        try {
                            d[x[0]] = func[i] ? x[1](d) : null;
                        }
                        catch (ex) {
                            d[x[0]] = (ex === null || ex === void 0 ? void 0 : ex.toString()) || "error";
                        }
                    });
                });
            }
            res(o);
        }).catch(rej);
    });
}
function CalJoin(left, right, hierarchy, mode, childName, key) {
    return new Promise((res, rej) => {
        Promise.all([left, right]).then((src) => {
            const [lsrc, rsrc] = src;
            childName = childName || "child";
            const entr = Object.entries(key);
            const dict = rsrc.reduce((p, c) => {
                const key = JSON.stringify(entr.map(x => c[x[1]]));
                const arr = p[key] || { used: false, data: [] };
                arr.data.push(c);
                p[key] = arr;
                return p;
            }, {});
            if (hierarchy !== false) {
                lsrc.forEach(c => {
                    var _a;
                    const key = JSON.stringify(entr.map(x => c[x[0]]));
                    c[childName] = ((_a = dict[key]) === null || _a === void 0 ? void 0 : _a.data) || [];
                    dict[key] = dict[key] || {};
                    dict[key].used = true;
                });
                if (mode === "outer") {
                    lsrc.push(...Object.entries(dict).filter(x => x[1].used === false).map(a => {
                        return { [childName]: a[1].data };
                    }));
                }
            }
            else {
                let m = lsrc.reduce((p, c) => {
                    var _a;
                    const key = JSON.stringify(entr.map(x => c[x[0]]));
                    const ks = dict[key];
                    if (ks)
                        dict[key].used = true;
                    const nc = ((_a = dict[key]) === null || _a === void 0 ? void 0 : _a.data) || [];
                    nc.length ? p.push(...nc.map(e => {
                        return Object.entries(e).reduce((a, x) => {
                            a[childName + '_' + x[0]] = x[1];
                            return a;
                        }, Object.assign({}, c));
                    })) : p.push(c);
                    return p;
                }, []);
                if (mode === "outer") {
                    Object.values(dict).filter(k => !k.used).map(a => {
                        m = a.data.reduce((x, e) => {
                            const ky = entr.reduce((p, c) => {
                                p[c[0]] = e[c[1]];
                                return p;
                            }, {});
                            return Object.entries(e).reduce((a, x) => {
                                a[childName + '_' + x[0]] = x[1];
                                return a;
                            }, ky);
                        }, []);
                    });
                }
                return res(m);
            }
            res(lsrc);
        }).catch((ex) => {
            rej("join error " + ex.toString());
        });
    });
}
function CalAggre(data, by, Func) {
    return new Promise((res, rej) => {
        data.then(x => {
            if (by === null || by === void 0 ? void 0 : by.length) {
                const pair = x.reduce((p, c) => {
                    const key = JSON.stringify(by.map(x => c[x]));
                    const k = p[key] || [];
                    k.push(c);
                    p[key] = k;
                    return p;
                }, {});
                const u = Object.entries(pair).map(data => {
                    const res = by.reduce((p, c) => {
                        p[c] = ((data[1][0]) || {})[c];
                        return p;
                    }, {});
                    Object.entries(Func).forEach(x => {
                        const v1 = data[1].map(e => e[x[0]]);
                        const [key, props] = x;
                        Object.entries(props).forEach(a => {
                            const b1 = a[1];
                            const a1 = typeof b1 === "string" ? [b1] : b1;
                            if (a1 === undefined)
                                return;
                            const v = a1 === null ? { "": v1.map(x => {
                                    if (x === null || (0, sharedlibrary_1.isElement)(x))
                                        return x;
                                    return `${x}`;
                                }) } : a1.reduce((x, y) => {
                                x[y] = v1.map(v => {
                                    if (v === null || v === undefined)
                                        return null;
                                    if ((0, sharedlibrary_1.isElement)(v))
                                        return v;
                                    if (Array.isArray(v)) {
                                        const ind = parseInt(a1[0]);
                                        if (isNaN(ind))
                                            return null;
                                        const u = v[ind];
                                        if ((0, sharedlibrary_1.isElement)(u) || u === null)
                                            return u;
                                        return `${u}`;
                                    }
                                    const arr = v[y];
                                    if (arr === null || arr === undefined || (0, sharedlibrary_1.isElement)(arr) || arr instanceof Date)
                                        return arr === undefined ? null : arr;
                                    return null;
                                });
                                return x;
                            }, {});
                            Object.entries(v).forEach(col => {
                                const akey = col[0].length ? `${key}` : `${key}-${col[0]}`;
                                const val = col[1];
                                switch (a[0]) {
                                    case "Min":
                                        res[`${akey}-Min`] = val.reduce((a, b) => a === null ? b : (b === null ? a : a < b ? a : b), val[0]);
                                        break;
                                    case "Max":
                                        res[`${akey}-Max`] = val.reduce((a, b) => a === null ? b : (b === null ? a : a > b ? a : b), val[0]);
                                        break;
                                    case "Range":
                                        res[`${akey}-Range`] = val.reduce((a, b) => {
                                            a[0] = a[0] === null ? b : (b === null ? a[0] : a[0] < b ? a[0] : b);
                                            a[1] = a[1] === null ? b : (b === null ? a[1] : a[1] > b ? a[1] : b);
                                            return a;
                                        }, [val[0], val[0]]);
                                        break;
                                    case "Count":
                                        res[`${akey}-Count`] = val.length;
                                        break;
                                    case "Sum":
                                        res[`${akey}-Sum`] = val.reduce((a, b) => {
                                            const tt = typeof b;
                                            if (tt === "string" || tt === "number") {
                                                if (a === null)
                                                    return b;
                                                try {
                                                    return a + b;
                                                }
                                                catch (ex) {
                                                    return null;
                                                }
                                            }
                                            return null;
                                        }, null);
                                        break;
                                    case "Avg":
                                        {
                                            const tot = val.reduce((a, b) => {
                                                let tt = typeof b;
                                                if (tt === "string") {
                                                    b = parseFloat(`${b}`);
                                                    tt = "number";
                                                }
                                                if (tt === "number" || tt === "bigint") {
                                                    if (a === null)
                                                        return b;
                                                    try {
                                                        return a + b;
                                                    }
                                                    catch (ex) {
                                                        return null;
                                                    }
                                                }
                                                return null;
                                            }, 0);
                                            if (tot !== null) {
                                                res[`${akey}-Avg`] = tot / val.length;
                                            }
                                        }
                                        break;
                                }
                            });
                        });
                    });
                    return res;
                });
                res(u);
            }
        }).catch(rej);
    });
}
function CalKeyValue(source, column, key, value, name) {
    return new Promise(res => {
        source.then(data => {
            data.forEach(x => {
                const v = x[column];
                let dic = {};
                if (Array.isArray(v)) {
                    dic = v.reduce((a, b) => {
                        if (b === null || Array.isArray(b) || (0, sharedlibrary_1.isElement)(b))
                            return a;
                        const kk = b[key], v = b[value];
                        a[`${kk}`] = v;
                        return a;
                    }, {});
                }
                x[name || column + "_dict"] = dic;
            });
            res(data);
        });
    });
}
function _QueryData(param) {
    switch (param.mode) {
        case "table": return CalSource(param);
        case "sql": return CalSql(param);
        case "query": return CalQuery(param.query);
        case "normal":
        case "outer": return CalJoin(_QueryData(param.left), _QueryData(param.right), param.hierarchy, param.mode, param.childName, param.key);
        case "filter": return CalFilter(_QueryData(param.source), param.criteria, param.newColumn);
        case "agg": return CalAggre(_QueryData(param.source), param.GroupBy, param.Func);
        case "keyvalue": return CalKeyValue(_QueryData(param.source), param.column, param.key, param.value, param.name);
        default: return Promise.reject(`Error mode is not defined, <${JSON.stringify(param)} not defined}>`);
    }
}
