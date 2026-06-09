"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.tableCurdRoute = tableCurdRoute;
function getDM(col, cfg) {
    const y = col.reduce((p, c) => {
        if (cfg && cfg[c.name] === "del")
            return p;
        switch (c.type) {
            case "complexArray":
                p[c.name] = { name: c.name, type: "array", subType: getDM(c.child.child), mode: undefined };
                return p;
            case "arrayModel":
                p[c.name] = { name: c.name, type: "array", subType: {}, mode: undefined };
                return p;
            case "complex":
                p[c.name] = { name: c.name, type: "object", subType: getDM(c.options), mode: undefined };
                return p;
            case "complexModel":
                p[c.name] = { name: c.name, type: "object", subType: getDM(c.child.child || []), mode: undefined };
                return p;
            case "options": {
                p[c.name] = {
                    name: c.name, type: "strarray", enum: c.options || [], subType: "string"
                };
                return p;
            }
            case "string":
            default: p[c.name] = {
                name: c.name, type: c.type === "date" || c.type === "dropdown" || c.type === "string" ? "string" : c.type, example: c.type === "date" ? new Date().toISOString() : undefined
            };
        }
        return p;
    }, {});
    return Object.assign(y, Object.entries(cfg || {}).reduce((p, c1) => {
        if (c1[1] === "del")
            return p;
        const c = c1[1];
        if (c.mode === "anyOf" || c.mode === "oneOf") {
            p[c1[0]] = c1[1];
            return p;
        }
        else {
            if (c.subType) {
                const u = c;
                p[c1[0]] = u;
                return p;
            }
            p[c1[0]] = {
                name: c1[0], type: c.type === "date" || c.type === "dropdown" || c.type === "string" ? "string" : c.type, example: c.type === "date" ? new Date().toISOString() : undefined
            };
        }
        return p;
    }, {}));
}
const sysCol = ["CreationTime", "UpdateTime", "CreatedBy", "UpdatedBy"];
function tableCurdRoute(ctrl, entity, alias, callback, mode) {
    var _a, _b, _c, _d, _e, _f, _g, _h, _j, _k, _l, _m, _o, _p, _q, _r, _s, _t;
    mode = (mode || "CURDI").toUpperCase();
    const name = alias || entity.table;
    function merge(cur, resp) {
        return (resp || []).reduce((p, r) => {
            var _a;
            const data = p[`${r.code}`] || [{}, null];
            const header = (((_a = r.header) === null || _a === void 0 ? void 0 : _a.length) ? r.header : "application/json") && (typeof r.content === "string" ? "text/plain" : "application/json");
            data[0][header.length ? header : "application/json"] = {
                description: undefined,
                response: r.content
            };
            p[`${r.code}`] = data;
            return p;
        }, cur);
    }
    const skipCol = (entity.TableType === "SYSTEM" ? sysCol : []).reduce((p, c) => {
        p[c] = "1";
        return p;
    }, {});
    if (mode.indexOf("R") >= 0) {
        ctrl.addRoute(`/${name}`, "get", (data) => {
            return new Promise((res, rej) => {
                entity.read({}, undefined, data.query.sys).then(x => {
                    var _a;
                    if ((_a = callback === null || callback === void 0 ? void 0 : callback.query) === null || _a === void 0 ? void 0 : _a.callback) {
                        callback.query.callback(x.data, data).then(res);
                    }
                    else {
                        res(x.data);
                    }
                }).catch(rej);
            });
        }, {
            deprecated: false,
            tag: (callback === null || callback === void 0 ? void 0 : callback.tag) || ("Data Entity " + entity.table), operationId: `${Math.random()}`,
            query: (_a = callback === null || callback === void 0 ? void 0 : callback.query) === null || _a === void 0 ? void 0 : _a.query, response: merge({ 200: [{
                        ["application/json"]: {
                            description: undefined,
                            response: {
                                name: `model-${entity.table}${((_b = callback === null || callback === void 0 ? void 0 : callback.query) === null || _b === void 0 ? void 0 : _b.query) ? "-query" : ""}`,
                                subType: Object.entries(Object.assign(getDM(entity.columns), ((_c = callback === null || callback === void 0 ? void 0 : callback.query) === null || _c === void 0 ? void 0 : _c.out) || {})).reduce((p, c) => {
                                    if (c[1] !== "del")
                                        p[c[0]] = c[1];
                                    return p;
                                }, {}),
                                mode: undefined,
                                type: "array"
                            }
                        }
                    }, ""] }, ((_d = callback === null || callback === void 0 ? void 0 : callback.query) === null || _d === void 0 ? void 0 : _d.ret) || []),
        });
    }
    if (mode.indexOf("I") >= 0) {
        ctrl.addRoute(`/${name}`, "get", (data) => {
            return new Promise((res, rej) => {
                var _a;
                entity.read({ criteria: { key: "id", doc: { key: "$eq", doc: data.param.id } } }, undefined, (_a = data.query) === null || _a === void 0 ? void 0 : _a.sys).then(x => {
                    var _a;
                    if (!x.data[0])
                        return rej({ code: 404, message: "id not found" });
                    if ((_a = callback === null || callback === void 0 ? void 0 : callback.id) === null || _a === void 0 ? void 0 : _a.callback) {
                        callback.id.callback(x.data[0], data).then(res).catch(rej);
                    }
                    else {
                        res(x.data[0]);
                    }
                }).catch(rej);
            });
        }, {
            deprecated: false,
            tag: (callback === null || callback === void 0 ? void 0 : callback.tag) || ("Data Entity " + entity.table), operationId: `${Math.random()}`,
            param: [{ name: "id", type: "string", required: true }],
            query: (_e = callback === null || callback === void 0 ? void 0 : callback.id) === null || _e === void 0 ? void 0 : _e.query, response: merge({ 200: [{
                        ["application/json"]: {
                            response: {
                                name: `model-${entity.table}${((_f = callback === null || callback === void 0 ? void 0 : callback.id) === null || _f === void 0 ? void 0 : _f.query) ? "-id" : ""}`,
                                subType: Object.entries(Object.assign(getDM(entity.columns), ((_g = callback === null || callback === void 0 ? void 0 : callback.id) === null || _g === void 0 ? void 0 : _g.out) || {})).reduce((p, c) => {
                                    if (c[1] !== "del")
                                        p[c[0]] = c[1];
                                    return p;
                                }, {}),
                                mode: undefined,
                                type: "object"
                            }
                        }
                    }, ""] }, (_h = callback === null || callback === void 0 ? void 0 : callback.id) === null || _h === void 0 ? void 0 : _h.ret)
        });
    }
    if (mode.indexOf("C") >= 0) {
        ctrl.addRoute(`/${name}`, "post", (data) => {
            return new Promise((res, rej) => {
                var _a;
                (((_a = callback === null || callback === void 0 ? void 0 : callback.insert) === null || _a === void 0 ? void 0 : _a.pre) ? callback.insert.pre(data.body, data) : Promise.resolve(data.body)).then(x => {
                    if (x === null)
                        return rej({ code: 500, message: "unable to create" });
                    entity.insert(x).then(ok => {
                        var _a;
                        (((_a = callback === null || callback === void 0 ? void 0 : callback.insert) === null || _a === void 0 ? void 0 : _a.callback) ? callback.insert.callback(x, data) : Promise.resolve()).then(() => {
                            res("OK");
                        }).catch(rej);
                    }).catch(rej);
                }).catch(rej);
            });
        }, {
            deprecated: false,
            tag: (callback === null || callback === void 0 ? void 0 : callback.tag) || ("Data Entity " + entity.table), operationId: `${Math.random()}`,
            body: {
                name: `model-${entity.table}${((_j = callback === null || callback === void 0 ? void 0 : callback.insert) === null || _j === void 0 ? void 0 : _j.sync) ? "-post" : ""}`,
                subType: getDM(entity.columns.filter(x => !skipCol[x.name]), ((_k = callback === null || callback === void 0 ? void 0 : callback.insert) === null || _k === void 0 ? void 0 : _k.sync) || {}),
                mode: undefined,
                type: "object"
            },
            query: (_l = callback === null || callback === void 0 ? void 0 : callback.insert) === null || _l === void 0 ? void 0 : _l.query, response: merge({ 200: [
                    {
                        ["application/json"]: {
                            response: {
                                name: `model-${entity.table}`,
                                subType: getDM(entity.columns),
                                mode: undefined,
                                type: "object"
                            }
                        }
                    }, ""
                ]
            }, (_m = callback === null || callback === void 0 ? void 0 : callback.insert) === null || _m === void 0 ? void 0 : _m.ret)
        });
    }
    if (mode.indexOf("U") >= 0) {
        ctrl.addRoute(`/${name}`, "put", (data) => {
            return new Promise((res, rej) => {
                var _a;
                data.body.id = data.param.id;
                (((_a = callback === null || callback === void 0 ? void 0 : callback.update) === null || _a === void 0 ? void 0 : _a.pre) ? callback.update.pre(data.body, data) : Promise.resolve(data.body)).then(x => {
                    if (x === null)
                        return rej({ code: 500, message: "unable to delete" });
                    entity.update(x).then(ok => {
                        var _a;
                        (((_a = callback === null || callback === void 0 ? void 0 : callback.update) === null || _a === void 0 ? void 0 : _a.callback) ? callback.update.callback(x, data) : Promise.resolve()).then(() => {
                            res("OK");
                        }).catch(rej);
                    }).catch(rej);
                }).catch(rej);
            });
        }, {
            deprecated: false,
            tag: (callback === null || callback === void 0 ? void 0 : callback.tag) || ("Data Entity " + entity.table), operationId: `${Math.random()}`,
            param: [{ name: "id", type: "string", required: true }],
            body: {
                name: `model-${entity.table}${((_o = callback === null || callback === void 0 ? void 0 : callback.update) === null || _o === void 0 ? void 0 : _o.sync) ? "-upd" : ""}`,
                subType: getDM(entity.columns.filter(x => !skipCol[x.name] && x.name !== "id"), ((_p = callback === null || callback === void 0 ? void 0 : callback.update) === null || _p === void 0 ? void 0 : _p.sync) || {}),
                mode: undefined,
                type: "object"
            },
            query: (_q = callback === null || callback === void 0 ? void 0 : callback.update) === null || _q === void 0 ? void 0 : _q.query, response: merge({ 200: [{
                        ["application/json"]: {
                            response: {
                                name: `model-${entity.table}`,
                                subType: getDM(entity.columns),
                                mode: undefined,
                                type: "object"
                            }
                        }
                    }, ""] }, (_r = callback === null || callback === void 0 ? void 0 : callback.update) === null || _r === void 0 ? void 0 : _r.ret)
        });
    }
    if (mode.indexOf("D") >= 0) {
        ctrl.addRoute(`/${name}`, "delete", (data) => {
            return new Promise((res, rej) => {
                var _a;
                (((_a = callback === null || callback === void 0 ? void 0 : callback.del) === null || _a === void 0 ? void 0 : _a.pre) ? callback.del.pre({ id: data.param.id }, data) : Promise.resolve({})).then(x => {
                    if (x === null)
                        return rej({ code: 500, message: "unable to delete" });
                    entity.removeByCriteria({ key: "id", doc: { key: "$eq", doc: data.param.id } }).then(data => {
                        var _a;
                        if (data[0]) {
                            if ((_a = callback === null || callback === void 0 ? void 0 : callback.del) === null || _a === void 0 ? void 0 : _a.callback)
                                return callback.del.callback(data[0], data).then(() => res(data[0])).catch(rej);
                            res(data[0]);
                        }
                        else {
                            rej({ code: 404, message: "data not found" });
                        }
                    }).catch(rej);
                }).catch(rej);
            });
        }, {
            deprecated: false,
            tag: (callback === null || callback === void 0 ? void 0 : callback.tag) || ("Data Entity " + entity.table), operationId: `${Math.random()}`,
            param: [{ name: "id", type: "string", required: true }],
            query: (_s = callback === null || callback === void 0 ? void 0 : callback.del) === null || _s === void 0 ? void 0 : _s.query, response: merge({ 200: [{
                        ["application/json"]: {
                            response: {
                                name: `model-${entity.table}`,
                                subType: getDM(entity.columns),
                                mode: undefined,
                                type: "object"
                            }
                        }
                    }, ""] }, (_t = callback === null || callback === void 0 ? void 0 : callback.del) === null || _t === void 0 ? void 0 : _t.ret)
        });
    }
}
