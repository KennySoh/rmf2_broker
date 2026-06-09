"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseStatus = exports.DatabaseConnection = exports.SavedQuery = exports.ProxyRequest = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
const schema = sharedlibrary_1.SYSTEM_CONSTANT.DB_SCHEMA;
const driver = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_DB_NAME;
class ProxyRequest extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "ProxyRequest", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", undefined, 128, true),
            new sharedlibrary_1.ColumnString("query", undefined, 260, false, { description: "ID from the query created", meta: "query" }),
            new sharedlibrary_1.ColumnString("pipeline", undefined, 260, false),
            new sharedlibrary_1.ColumnString("servicePath", undefined, 512, false),
            new sharedlibrary_1.ColumnOptions("context", []),
            new sharedlibrary_1.ColumnInteger("interval", undefined, { description: "update frequency by seconds" })
        ]);
        ProxyRequest.instance = this;
    }
}
exports.ProxyRequest = ProxyRequest;
class SavedQuery extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "data_saved_query", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true),
            new sharedlibrary_1.ColumnComplex("query", [], undefined, { required: true }),
            new sharedlibrary_1.ColumnString("desc", "multiline"),
            new sharedlibrary_1.ColumnDate("CreationTime", false),
            new sharedlibrary_1.ColumnDate("UpdateTime", false),
            new sharedlibrary_1.ColumnString("CreatedBy", "string", 128, false),
            new sharedlibrary_1.ColumnString("UpdatedBy", "string", 128, false)
        ]);
        SavedQuery.instance = this;
    }
    read(query, newColumn, system) {
        if (system) {
            return (0, drivers_1.GetDataById)(query, "query", this, (id, data) => {
                return {
                    id, query: data, desc: "#System Query ", CreatedBy: "-", UpdatedBy: "-", CreationTime: new Date(), UpdateTime: new Date()
                };
            }, newColumn);
        }
        return super.read(query, newColumn);
    }
    getById(query) {
        return new Promise((res, rej) => {
            this.read({ criteria: { key: "id", doc: { key: "$eq", doc: query } } }).then(r => {
                if (r.data[0]) {
                    return res(r.data[0]);
                }
                ;
                rej("record not found");
            }).catch(() => {
                rej("error");
            });
        });
    }
}
exports.SavedQuery = SavedQuery;
class DatabaseConnection extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "DatabaseConnection", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true),
            new sharedlibrary_1.ColumnString("description", "multiline", undefined, false),
            new sharedlibrary_1.ColumnString("type", "string", 128, false),
            new sharedlibrary_1.ColumnComplex("config", [new sharedlibrary_1.ColumnString("host")], undefined, { required: true }),
            new sharedlibrary_1.ColumnInteger("active", false)
        ]);
        DatabaseConnection.instance = this;
    }
    read(query, newColumn) {
        return new Promise(res => {
            super.read({}, newColumn).then(a => {
                const dr = drivers_1.DbConnection.connections["@SYSTEM@"];
                a.data.push({ id: "@SYSTEM@", description: "System generated", type: dr.driver.name(), config: dr.Config || { host: "" }, active: 1, CreationTime: new Date(), UpdateTime: new Date(), CreatedBy: "", UpdatedBy: "" });
                let arr = (0, drivers_1.filterArray)(a.data, query.criteria);
                const count = arr.length;
                if (query.order) {
                    const f = query.order.field;
                    arr.sort((a, b) => {
                        if (a[f] === null) {
                            return 1;
                        }
                        else {
                            if (b[f] === null) {
                                return 1;
                            }
                            else {
                                return a[f] > b[f] ? 1 : -1;
                            }
                        }
                    });
                }
                if (query.pagination) {
                    const start = query.pagination.current_page * query.pagination.page_size;
                    const end = query.pagination.page_size + start;
                    arr = arr.slice(start, end);
                }
                a.data = arr;
                a.count = count;
                res(a);
            });
        });
    }
    insert(...data) {
        data = data.filter(x => x.id !== "@SYSTEM@");
        return super.insert(...data);
    }
}
exports.DatabaseConnection = DatabaseConnection;
class DatabaseStatus extends drivers_1.TableDataDB {
    constructor(broadcast) {
        super(`${driver}`, "@status", schema, true, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true),
            new sharedlibrary_1.ColumnString("description", "multiline", undefined, false),
            new sharedlibrary_1.ColumnString("status", "string", 128),
            new sharedlibrary_1.ColumnDate("update")
        ]);
        this.broadcast = broadcast;
        DatabaseStatus.instance = this;
    }
    read(query, newColumn) {
        return new Promise((res, rej) => {
            (DatabaseConnection.instance || new DatabaseConnection(this.broadcast)).read(query).then(data => {
                var _a;
                (((_a = data.data) === null || _a === void 0 ? void 0 : _a.length) ? Promise.all(data.data.map(s => new Promise(res => {
                    const e = drivers_1.DbConnection.connections[s.id];
                    if (!e)
                        return res([s.id, "deleted"]);
                    if (s.id === "@SYSTEM@")
                        return res([s.id, "connected"]);
                    const cur = DatabaseStatus.status[s.id];
                    const time = new Date().getTime();
                    if (cur && cur[0] > time) {
                        return res([s.id, cur[1]]);
                    }
                    e.connect().then(ok => {
                        DatabaseStatus.status[s.id] = [time + 60000, ok ? "connected" : "error"];
                        ok.close().finally(() => {
                            res([s.id, ok ? "connected" : "error"]);
                        });
                    }).catch((ex) => {
                        logger.error(ex);
                        DatabaseStatus.status[s.id] = [time + 60000, "error"];
                        res([s.id, "error"]);
                    });
                }))) : Promise.resolve([])).then(x => {
                    const d = data.data.map((e, i) => {
                        return { id: e.id, description: e.description, status: x[i][1], update: new Date() };
                    });
                    res({ data: d, count: x.length });
                });
            }).catch(ex => {
                logger.error(ex);
                rej();
            });
        });
    }
}
exports.DatabaseStatus = DatabaseStatus;
DatabaseStatus.status = {};
