"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const fs_1 = __importDefault(require("fs"));
const crypto_1 = require("crypto");
const system_1 = require("../entities/system");
const drivers_1 = require("@rmf/drivers");
const query_1 = require("../query/query");
const webAppModule_1 = require("@rmf/webAppModule");
//connection: string, schema:string, table: string, crteria?:QueryCriteria, mode:"table",newColumn?:KeyValuePair<string>
const QUERY_SOURCE = ["query.queries", "query.source", "query.sql", "query.join", "query.filter", "query.todict", "query.agg"];
const sysCol = ["CreationTime", "UpdateTime", "CreatedBy", "UpdatedBy"];
const QueryStructure = { name: "query", mode: "oneOf", type: [
        { mode: "", type: "object", name: "query.source", subType: {
                mode: { mode: "", name: "", type: "string", enum: ["table"] },
                connection: { mode: "", name: "", type: "string" },
                schema: { mode: "", name: "", type: "string" },
                table: { mode: "", name: "", type: "string" },
                criteria: {
                    mode: "", type: "object", name: "query.criteria", subType: {
                        criteria: {
                            name: "", mode: "oneOf", type: [
                                { mode: "", type: "object", name: "query.filter", subType: {
                                        key: { mode: "", type: "string", name: "" },
                                        doc: { mode: "", type: "any", name: "" }
                                    } },
                                { mode: "", type: "object", name: "query.groupfilter", subType: {
                                        key: { mode: "", type: "string", name: "", enum: ["$and", "$or"] },
                                        doc: { mode: "", type: "array", name: "", subType: {
                                                key: { mode: "", type: "string", name: "" },
                                                doc: { mode: "", type: "any", name: "" }
                                            } }
                                    } }
                            ]
                        }
                    }
                },
                newColumn: {
                    mode: "", type: "object", name: "", subType: {}
                }
            } },
        { mode: "", type: "object", name: "query.queries", subType: {
                mode: { mode: "", name: "mode", type: "string", enum: ["query"] },
                query: { mode: "", name: "query", type: "string" }
            } },
        { mode: "", type: "object", name: "query.sql", subType: {
                mode: { mode: "", name: "mode", type: "string" },
                connection: { mode: "", name: "mode", type: "string", enum: ["sql"] },
                sql: { mode: "", name: "sql", type: "string" }
            } }, {
            mode: "", type: "object", name: "query.join", subType: {
                mode: { mode: "", name: "", type: "string", enum: ["normal", "outer"] },
                key: { mode: "", type: "object", name: "", subType: {} },
                hierarchy: { mode: "", type: "boolean", name: "" },
                left: {
                    name: "", mode: "oneOf", type: QUERY_SOURCE.map(x => {
                        return { mode: "", name: x, type: "object", subType: undefined };
                    })
                },
                right: {
                    name: "", mode: "oneOf", type: QUERY_SOURCE.map(x => {
                        return { mode: "", name: x, type: "object", subType: undefined };
                    })
                }
            }
        }, {
            mode: "", type: "object", name: "query.filter", subType: {
                mode: { mode: "", name: "", type: "string", enum: ["filter"] },
                source: { mode: "oneOf", name: "", type: QUERY_SOURCE.map(x => {
                        return { mode: "", name: x, type: "object", subType: undefined };
                    }) },
                criteria: {
                    mode: "", type: "object", name: "query.criteria", subType: {
                        criteria: {
                            name: "", mode: "oneOf", type: [
                                { mode: "", type: "object", name: "query.filter", subType: {
                                        key: { mode: "", type: "string", name: "" },
                                        doc: { mode: "", type: "any", name: "" }
                                    } },
                                { mode: "", type: "object", name: "query.groupfilter", subType: {
                                        key: { mode: "", type: "string", name: "", enum: ["$and", "$or"] },
                                        doc: { mode: "", type: "array", name: "", subType: {
                                                key: { mode: "", type: "string", name: "" },
                                                doc: { mode: "", type: "any", name: "" }
                                            } }
                                    } }
                            ]
                        },
                        project: { mode: "", type: "strarray", subType: "string", name: "" },
                        group: { mode: "", type: "strarray", subType: "string", name: "" },
                        sum: { mode: "", type: "strarray", subType: "string", name: "" },
                        mnax: { mode: "", type: "strarray", subType: "string", name: "" },
                        min: { mode: "", type: "strarray", subType: "string", name: "" },
                        select: { mode: "", type: "string", name: "", enum: ["first", "last"] },
                        order: {
                            mode: "", type: "object", name: "", subType: { field: { mode: "", type: "string", name: "" }, ascending: { mode: "", type: "boolean", name: "" } }
                        },
                        pagination: {
                            mode: "", type: "object", name: "", subType: { page_size: { mode: "", type: "number", name: "" }, current_page: { mode: "", type: "number", name: "" } }
                        }
                    }
                },
                newColumn: {
                    mode: "", type: "object", subType: {}, name: "Query Criteria",
                }
            }
        }, {
            mode: "", type: "object", name: "query.todict", subType: {
                source: { mode: "oneOf", name: "", type: QUERY_SOURCE.map(x => {
                        return { mode: "", name: x, type: "object", subType: undefined };
                    }) },
                key: { mode: "", name: "", type: "string" },
                mode: { mode: "", name: "", type: "string", enum: ["keyvalue"] },
            }
        }, {
            mode: "", type: "object", name: "query.agg", subType: {
                source: { mode: "oneOf", name: "", type: QUERY_SOURCE.map(x => {
                        return { mode: "", name: x, type: "object", subType: undefined };
                    }) },
                mode: { mode: "", name: "", type: "string", enum: ["agg"] },
                GroupBy: { mode: "", name: "", type: "strarray", subType: "string" },
                Func: { mode: "", name: "", description: "Agg Key " + ["Min", "Max", "Range", "Count", "Avg", "Sum"].join(", "), type: "object", subType: {} }
            }
        }
    ] };
const PARAMETER_QUERY = {
    mode: "", type: "object", name: "", subType: {
        name: { mode: "", type: "string", required: true, name: "" },
        desc: { mode: "", type: "string", required: false, name: "" },
        query: QueryStructure
    }
};
function CheckFile(d) {
    const a = null;
    return Buffer.isBuffer(d.data);
}
function GetData(data, files, id) {
    return Object.entries(data).reduce((p, c) => {
        const d = c[1];
        if (d === null || Array.isArray(d) || (0, sharedlibrary_1.isElement)(d)) {
            p[c[0]] = d;
            return p;
        }
        if (CheckFile(d)) {
            files[`${id}.${c[0]}`] = d.data;
            p[c[0]] = d.originalname;
            return p;
        }
        p[c[0]] = GetData(d, files, id ? c[0] : `${id}.${c[0]}`);
        return p;
    }, {});
}
function prepareData(driver, config, checkChange = false) {
    return new Promise((res, rej) => {
        const d = drivers_1.DbDriver.drivers[driver];
        const cn = drivers_1.DbConnection.connections[config.id];
        if (!d)
            return rej({ code: 500, message: `${driver} not found` });
        if (checkChange && cn && (cn.driver.name() !== d.name()))
            return rej({ code: 500, message: "update connection database driver not allowed" });
        const files = {};
        const cfg = { id: config.id, config: GetData(config.config, files, config.id) };
        (Object.keys(files).length ? new Promise(res => fs_1.default.mkdir(`./data/${config.id}`, () => {
            Promise.all(Object.entries(files).map(f => new Promise(res => {
                fs_1.default.writeFile(`./data/${config.id}/${f[0]}`, f[1], () => res());
            }))).finally(() => res());
        })) : Promise.resolve()).finally(() => {
            d.create(cfg.id, cfg.config).then(conn => {
                conn.close().finally(() => {
                    d.config().forEach(col => {
                        const val = cfg.config[col.name];
                        if (val && col.type === "string" && col.SubType === "password") {
                            cfg.config[col.name] = "\t" + (0, sharedlibrary_1.encrypt)(`${val}`, sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_SECRET).toString("base64");
                        }
                    });
                    res(cfg);
                });
            }).catch(rej);
        });
    });
}
function connectDb(driver, name, config) {
    return new Promise((res, rej) => {
        const dr = new Date();
        if (drivers_1.DbConnection.connections[name])
            return rej({ code: 500, message: "connection already defined" });
        const d = drivers_1.DbDriver.drivers[driver];
        prepareData(driver, { id: name, config }).then(config => {
            const s = {
                id: name, description: "", type: driver, active: 1, config: config.config, CreatedBy: "system", UpdatedBy: "system",
                CreationTime: dr, UpdateTime: dr
            };
            system_1.DatabaseConnection.instance.insert(s).then(() => {
                if (drivers_1.DbConnection.connections[name])
                    return res("OK");
                d.create(name, config.config).then(c => {
                    drivers_1.DbConnection.connections[name] = c;
                    res("OK");
                }).catch(er => {
                    res("DB updated but unable to create connection");
                });
            }).catch(() => {
                res("FAILED");
            });
        });
    });
}
function updateDb(driver, name, config) {
    return new Promise((res, rej) => {
        if (!drivers_1.DbConnection.connections[name])
            return rej({ code: 500, message: "connection does defined" });
        delete drivers_1.DbConnection.connections[name];
        const d = drivers_1.DbDriver.drivers[driver];
        prepareData(driver, { id: name, config }, true).then(cfg => {
            const ret = Object.assign({ UpdatedBy: "system", UpdateTime: new Date() }, cfg.config, { id: name, type: driver, description: config.description ? `${config.description}` : undefined, active: config.active || 1 });
            system_1.DatabaseConnection.instance.update(ret).then(a => {
                if (drivers_1.DbConnection.connections[name])
                    return res("OK");
                d.create(name, cfg.config).then(c => {
                    drivers_1.DbConnection.connections[name] = c;
                    res("OK");
                }).catch(er => {
                    res("DB updated but unable to create connection");
                });
            }).catch(rej);
        }).catch(rej);
    });
}
const POST = "Context broker Posting Service";
class ConnectionRoute extends sharedlibrary_1.WebController {
    shutdown() {
        Object.values(this.timer).forEach(n => clearInterval(n));
        return Promise.resolve();
    }
    sending(proxy) {
        return new Promise(Res => {
            system_1.SavedQuery.instance.read({ criteria: { key: "id", doc: { key: "$eq", doc: proxy.query } } }).then(data => {
                const y = data.data[0];
                if (y) {
                    (0, query_1.QueryData)(y.query).then(data => {
                        (0, webAppModule_1.sending)(data, proxy.context, proxy.servicePath, proxy.pipeline).finally(() => {
                            Res();
                        });
                    }).catch(Res);
                }
                else {
                    Res();
                }
            });
        });
    }
    constructor(app, protect) {
        super(app, "/database");
        this.timer = {};
        Object.entries(drivers_1.DbDriver.drivers).forEach(x => {
            const CC = x[1].config().reduce((p, c) => {
                switch (c.type) {
                    case "string":
                        if (c.SubType === "password") {
                            p[c.name] = { mode: "", type: {
                                    type: c.type, format: "password"
                                }, name: c.name, required: c.isRequried };
                            break;
                        }
                    case "boolean":
                    case "integer":
                    case "date":
                    case "number":
                        p[c.name] = { mode: "", type: c.type, name: c.name, required: c.isRequried };
                        break;
                    case "file":
                        p[c.name] = { mode: "", type: c.type, name: c.name, required: c.isRequried };
                        break;
                    case "dropdown":
                        p[c.name] = { mode: "", type: "string", name: c.name, enum: c.options, required: c.isRequried };
                        break;
                    case "options":
                        p[c.name] = { mode: "", type: "strarray", enum: c.options, name: c.name, required: c.isRequried };
                        break;
                }
                return p;
            }, {});
            this.addRoute("/db/" + x[0], "post", cb => {
                var _a, _b, _c;
                if (!((_a = cb.body) === null || _a === void 0 ? void 0 : _a.id))
                    throw { code: 500, message: "name not defined" };
                return connectDb(x[0], (_b = cb.body) === null || _b === void 0 ? void 0 : _b.id, (_c = cb.body) === null || _c === void 0 ? void 0 : _c.config);
            }, {
                body: {
                    mode: "", type: "object", name: "", subType: {
                        id: { name: "id", mode: "", type: "string", required: true },
                        config: { name: x[0] + ".config", mode: "", type: "object", subType: CC, required: true }
                    }
                },
                operationId: (0, crypto_1.randomUUID)(), response: {}, tag: "Data Entity DatabaseConnection", deprecated: false
            });
            this.addRoute("/db/" + x[0], "put", cb => {
                return updateDb(x[0], cb.param.id, cb.body || {});
            }, {
                param: [{ mode: "", type: "string", name: "id", required: true }],
                body: {
                    mode: "", type: "object", name: "", subType: {
                        config: { name: x[0] + ".config", mode: "", type: "object", subType: CC, required: true },
                        description: { name: "", mode: "", type: "string" },
                        active: { name: "", mode: "", type: "number" }
                    }
                },
                operationId: (0, crypto_1.randomUUID)(), response: {}, tag: "Data Entity DatabaseConnection", deprecated: false
            });
        });
        (0, drivers_1.tableCurdRoute)(this, system_1.DatabaseConnection.instance, "db", {
            query: {
                callback: (data) => new Promise(res => {
                    system_1.DatabaseStatus.instance.read({}).then(o => {
                        const r = (o.data || []).reduce((p, c) => {
                            p[c.id] = { status: c.status, update: c.update };
                            return p;
                        }, {});
                        res((data || []).map((x) => {
                            x.config = undefined;
                            return Object.assign(x, r[x.id]);
                        }));
                    });
                }), out: { config: "del", status: { name: "", type: "string" }, update: { name: "", type: "string" } }
            },
            del: {
                pre: (data) => Promise.resolve(data.id === "@SYSTEM@" ? null : {})
            }
        }, "RDI");
        (0, drivers_1.tableCurdRoute)(this, system_1.SavedQuery.instance, "query", {
            tag: "Database Queries",
            insert: {
                pre: (data) => new Promise(res => {
                    (0, query_1.QueryData)(data.query).then(x => {
                        res(data);
                    }).catch(() => res(null));
                }),
                sync: (0, sharedlibrary_1.standard_sync)([], { query: QueryStructure })
            },
            update: {
                pre: (data) => new Promise(res => {
                    (0, query_1.QueryData)(data.query).then(x => {
                        res(data);
                    }).catch(() => res(null));
                }),
                sync: (0, sharedlibrary_1.standard_sync)([], { query: QueryStructure })
            }, id: {
                out: { query: QueryStructure },
                query: [{ name: "query", type: "boolean" }],
                callback: (data, web) => new Promise((res, rej) => {
                    if (web.query.query && data) {
                        const func = data.query;
                        return (0, query_1.QueryData)(func).then(c => {
                            res(c);
                        }).catch(rej);
                    }
                    res(data);
                }), ret: [
                    { code: 201, header: "application/json", content: { name: "", type: "array", subType: {}, mode: "" } }
                ]
            },
        });
        (0, drivers_1.tableCurdRoute)(this, system_1.ProxyRequest.instance, "proxy", {
            insert: {
                pre: (d) => {
                    return Promise.resolve((d.interval || 1) < 1 ? null : d);
                }, callback: (d, req) => {
                    return new Promise(Res => {
                        if (d.interval !== null) {
                            const t = d.interval;
                            this.timer[d.id] = setInterval(() => {
                                this.sending(d).finally(() => { });
                            }, t * 1000);
                        }
                        this.sending(d).finally(() => {
                            Res(d);
                        });
                    });
                }
            }, update: {
                pre: (d) => {
                    return Promise.resolve((d.interval || 1) < 1 ? null : d);
                }, callback: (d, req) => {
                    if (this.timer[d.id])
                        clearInterval(this.timer[d.id]);
                    return new Promise(Res => {
                        if (d.interval !== null) {
                            const t = d.interval;
                            this.timer[d.id] = setInterval(() => {
                                this.sending(d).finally(() => { });
                            }, t * 1000);
                        }
                        this.sending(d).finally(() => {
                            Res(d);
                        });
                    });
                }
            }, del: {
                callback: (d) => {
                    if (this.timer[d.id])
                        clearInterval(this.timer[d.id]);
                    return Promise.resolve(d);
                }
            }
        });
        this.addRoute("/driver", "get", () => {
            return Promise.resolve(Object.keys(drivers_1.DbDriver.drivers));
        }, {
            tag: "Database", operationId: (0, crypto_1.randomUUID)(), deprecated: false, response: {
                200: [{ response: {
                            response: { name: "", type: "strarray", subType: "string", example: JSON.stringify(Object.keys(drivers_1.DbDriver.drivers)) }
                        } }, ""],
            }
        });
        /*
            //#region driver
            @response("200", FromObject("",Object.keys(DbDriver.drivers)))
            @endPoint("get","/driver",{tag:"Database"})
            driver(meta:WebEndPoint<{},undefined,{}>){
                return Object.keys(DbDriver.drivers);
            }
            //#endregion
        
            //#region driverInfo
            @response("200",
                FromObject("DriverDetails",Object.entries(DbDriver.drivers)[0][1].config().map(c=>{
                    return {name:c.name, type: c.type, required: c.isRequried};
                })))
            @param("id","string",{required:true, opts:Object.keys(DbDriver.drivers) })
            @endPoint("get","/driver",{tag:"Database"})
            driverInfo(meta:WebEndPoint<{},{id:string},{}>){
                const x = DbDriver.drivers[meta.param.id];
                if(!x)throw { code: 404, message:"Driver not found" }
                return x.config().map(c=>{
                    return {name:c.name, type: c.type, required: c.isRequried};
                })
            }
        */
    }
    id() { return "Connectors"; }
    trigger(meta) {
        return new Promise((Res, Rej) => {
            system_1.ProxyRequest.instance.read({ criteria: { key: "id", doc: { key: "$eq", doc: meta.param.id } } }).then(ds => {
                const d = ds.data[0];
                if (!d)
                    return Rej({ code: 404, message: "no proxy request found" });
                if (this.timer[d.id])
                    clearInterval(this.timer[d.id]);
                if (d.interval !== null) {
                    const t = d.interval;
                    this.timer[d.id] = setInterval(() => {
                        this.sending(d).finally(() => { });
                    }, t * 1000);
                }
                this.sending(d).finally(() => {
                    Res(d);
                });
            });
        });
    }
    getTag(meta) {
        const x = (webAppModule_1.MemoryCache.instance ? webAppModule_1.MemoryCache.instance.flush() : Promise.resolve());
        return new Promise(res => {
            x.finally(() => {
                res(drivers_1.DbConnection.__flag);
            });
        });
    }
    //#endregion
    //#region TEST_PROXY
    testQuery(config) {
        const js = config.body;
        return new Promise((res, rej) => {
            (0, query_1.QueryData)(js).then(d => {
                res(d);
            }).catch((ex) => {
                rej({ code: 500, message: ex });
            });
        });
    }
}
exports.default = ConnectionRoute;
__decorate([
    (0, sharedlibrary_1.param)("id", "string", { required: true }),
    (0, sharedlibrary_1.endPoint)("post", "/trigger", { tag: POST }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "trigger", null);
__decorate([
    (0, sharedlibrary_1.endPoint)("get", "/verify", { tag: "Database", description: "check for unclose database connection" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "getTag", null);
__decorate([
    (0, sharedlibrary_1.body)((PARAMETER_QUERY.subType || {})["query"]),
    (0, sharedlibrary_1.endPoint)("post", "/test", { tag: "Database Queries" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "testQuery", null);
