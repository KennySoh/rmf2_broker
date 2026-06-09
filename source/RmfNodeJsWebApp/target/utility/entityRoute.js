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
Object.defineProperty(exports, "__esModule", { value: true });
exports.ConnectionRoute = void 0;
exports.filter = filter;
const drivers_1 = require("@rmf/drivers");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const logger = (0, sharedlibrary_1.getLog)();
function mapCriteria(q, entity, config) {
    if ((0, sharedlibrary_1.isGroupFilter)(q)) {
        q.doc = q.doc.map(x => mapCriteria(x, entity, config));
    }
    else {
        q.key = config[q.key] || q.key;
    }
    return q;
}
function filter(QUERY, entity, config) {
    const cr = QUERY.reduce((p, c) => {
        const u = (0, drivers_1.getCriteria)(c);
        if (!u)
            return p;
        const a = p[u[0]] || [];
        a.push(u[1]);
        p[u[0]] = a;
        return p;
    }, {});
    const cr1 = Object.entries(cr).reduce((p, c) => {
        const t = c[1], cf = c[0];
        p.push(...t.map(x => {
            const typ = entity.columns.filter(x => x.display === c[0])[0];
            if (!typ)
                throw new Error("Column not found " + c[0]);
            var val = x[1];
            if (x[0] === "@@" && (val === null || Array.isArray(val))) {
                const arr = val.map(c => ({ key: typ.name, doc: { key: "$eq", doc: (0, drivers_1.getValueToType)(typ.type, c) } }));
                return arr.length > 1 ? { key: "$or", doc: arr } : arr[0];
            }
            if (x[0] !== "@@" && !Array.isArray(val)) {
                return { key: cf, doc: { key: (0, drivers_1.transformOp)(x[0]), doc: (0, drivers_1.getValueToType)(typ.type, val) } };
            }
            throw new Error("incompatible value");
        }));
        return p;
    }, []);
    return cr1.map(x => mapCriteria(x, entity, config));
}
class ConnectionRoute extends sharedlibrary_1.WebController {
    id() {
        return "Table Entities";
    }
    constructor(app, protect) {
        super(app, "/entity");
    }
    //#region entities
    getEntity(meta) {
        return Object.entries(drivers_1.TableDataDB.all_instances).reduce((p, c) => {
            return Object.entries(c[1]).reduce((x, y) => {
                x.push({ connect: c[0], schema: y[1].schema, table: y[1].table });
                return x;
            }, p);
        }, []);
    }
    getEntityId(meta) {
        const { connect, schema, table } = meta.param;
        const d = drivers_1.TableDataDB.all_instances[connect];
        if (!d)
            throw { code: 404, message: "entity not available" };
        const e = Object.values(d).filter(x => x.schema === schema && x.table === table)[0];
        if (!e)
            throw { code: 404, message: "entity not available" };
        return { connect, schema, table, readonly: e.isView, column: e.columns.map(a => ({ name: a.name, type: a.type, desc: a.description, key: a.isPK })) };
    }
    getSchema(meta) {
        const conn = drivers_1.TableDataDB.all_instances[meta.param.connect];
        const tab = Object.values(conn || {}).find(x => x.schema === meta.param.schema && x.table === meta.param.table);
        if (!tab)
            throw { code: 404, message: "entity not found" };
        return new Promise((res, rej) => {
            try {
                const x = {
                    connection: meta.param.connect,
                    schema: tab.schema,
                    table: tab.table,
                    columns: tab.columns.map(c => {
                        switch (c.type) {
                            case "complex":
                            case "complexModel": return { name: c.name, display: c.display || c.name, key: c.isPK, description: c.description };
                            case "file": throw c.type + " type not supported for Database operation";
                            case "options":
                            case "dropdown": return { name: c.name, display: c.display || c.name, key: c.isPK, description: c.description, options: c.options };
                            case "string":
                            case "number":
                            case "date":
                            case "boolean":
                            case "integer":
                            case "arrayModel": return { name: c.name, display: c.display || c.name, key: c.isPK, description: c.description };
                        }
                    })
                };
                res(x);
            }
            catch (ex) {
                rej({ code: 500, message: "error..." + ex });
            }
        });
    }
    //#endregion
    find(meta) {
        const conn = drivers_1.TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn || {}).find(x => x.schema === meta.param.schema && x.table === meta.param.table);
        if (!entity)
            throw { code: 404, message: "entity not found" };
        const cfg = entity.columns.reduce((p, c) => {
            p[c.display] = c.name;
            return p;
        }, {});
        const { query, page, size, project, order, newColumn } = meta.query || {};
        const QUERY = (typeof query === "string" ? query.split("|") : query) || [];
        const PROJECT = (typeof project === "string" ? project.split("|") : project) || [];
        let ORDER = null;
        if (order) {
            const a = order.substring(0, 1);
            const o = (a === "-" || a === "+") ? order.substring(1) : order;
            ORDER = [o, a === "+"];
        }
        ;
        const cr1 = filter(QUERY, entity, cfg);
        const pg = size && size > 0 ? {
            page_size: size,
            current_page: page || 0
        } : undefined;
        const NC = newColumn ? (Array.isArray(newColumn) ? newColumn : [newColumn]) : undefined;
        const ccr = { project: PROJECT.length ? PROJECT : undefined, pagination: pg, order: ORDER ? { field: ORDER[0], ascending: ORDER[1] } : undefined, criteria: cr1.length ? { key: "$and", doc: cr1 } : cr1[0] };
        return new Promise((res, rej) => {
            entity.read(ccr, NC === null || NC === void 0 ? void 0 : NC.reduce((p, c) => {
                const ind = c.indexOf("=");
                if (ind > 0) {
                    p[c.substring(0, ind)] = c.substring(ind + 1).trim();
                }
                return p;
            })).then(x => {
                res(x);
            }).catch(ex => {
                logger.error(ex);
                rej({ code: 500, message: ex });
            });
        });
    }
    insert(meta) {
        const conn = drivers_1.TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn || {}).find(x => x.schema === meta.param.schema && x.table === meta.param.table);
        if (!entity)
            throw { code: 404, message: "entity not found" };
        if (entity.isView)
            throw { code: 501, message: "insert on the entity not allowed" };
        return entity.insert(...Array.isArray(meta.body) ? meta.body : [meta.body]);
    }
    update(meta) {
        const conn = drivers_1.TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn || {}).find(x => x.schema === meta.param.schema && x.table === meta.param.table);
        if (!entity)
            throw { code: 404, message: "entity not found" };
        if (entity.isView)
            throw { code: 501, message: "insert on the entity not allowed" };
        return (meta.query.insert ? entity.updateAppend(meta.body) : entity.update(meta.body));
    }
    deleteByKey(meta) {
        const conn = drivers_1.TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn || {}).find(x => x.schema === meta.param.schema && x.table === meta.param.table);
        if (!entity)
            throw { code: 404, message: "entity not found" };
        if (entity.isView)
            throw { code: 501, message: "insert on the entity not allowed" };
        const keys = entity.columns.filter(x => x.isPK);
        const len = (meta.query.key || []).length;
        if (len !== keys.length && !meta.query.flush)
            throw { code: 500, message: `expected key is expected [${keys.map(x => x.name).join(", ")}]` };
        if (meta.query.flush && len)
            throw { code: 500, message: `flush and key cannot be toogether` };
        return entity.remove(...meta.query.key || []);
    }
    deleteCriteria(meta) {
        const conn = drivers_1.TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn || {}).find(x => x.schema === meta.param.schema && x.table === meta.param.table);
        if (!entity)
            throw { code: 404, message: "entity not found" };
        if (entity.isView)
            throw { code: 501, message: "insert on the entity not allowed" };
        const { query } = meta.query || {};
        const QUERY = (typeof query === "string" ? query.split("|") : query) || [];
        const cfg = entity.columns.reduce((p, c) => {
            p[c.display] = c.name;
            return p;
        }, {});
        const cr1 = filter(QUERY, entity, cfg);
        const cr = cr1.length ? { key: "$and", doc: cr1 } : cr1[0];
        return entity.removeByCriteria(cr);
    }
}
exports.ConnectionRoute = ConnectionRoute;
__decorate([
    (0, sharedlibrary_1.response)("200", (0, sharedlibrary_1.FromObject)("", [{ connect: "connection name", schema: "schema", table: "table" }])),
    (0, sharedlibrary_1.endPoint)("get", "/entities", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "getEntity", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.response)("200", (0, sharedlibrary_1.FromObject)("", [{ connect: "connection name", schema: "schema", table: "table", readonly: true, column: [{
                    name: "column", type: "string", key: true, desc: "description"
                }] }])),
    (0, sharedlibrary_1.endPoint)("get", "/schema", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "getEntityId", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.response)("200", { mode: "", type: "object", name: "entity.schema", subType: {
            connection: { mode: "", type: "string", name: "" },
            schema: { mode: "", type: "string", name: "" },
            table: { mode: "", type: "string", name: "" },
            columns: {
                mode: "", type: "array", name: "", subType: {
                    name: { mode: "", type: "string", name: "" },
                    display: { mode: "", type: "string", name: "" },
                    key: { mode: "", type: "boolean", name: "" },
                    description: { mode: "", type: "object", name: "", subType: {} },
                    options: { name: "", mode: "", type: "array", subType: undefined }
                }
            }
        } }),
    (0, sharedlibrary_1.endPoint)("get", "/definition", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "getSchema", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.query)("newColumn", "strarray", { subtype: "string", desc: `=data["field name"]` }),
    (0, sharedlibrary_1.query)("project", "strarray", { subtype: "string", desc: "table column name" }),
    (0, sharedlibrary_1.query)("page", { type: "integer", minimum: 0 }),
    (0, sharedlibrary_1.query)("size", { type: "integer", minimum: 0 }),
    (0, sharedlibrary_1.query)("order", "string", { desc: "field name, put (+/-) to indicate ascending or descending", subtype: "string" }),
    (0, sharedlibrary_1.query)("query", "strarray", { subtype: "string", desc: `({field}) ${sharedlibrary_1.OP.join(",")} ({value})` }),
    (0, sharedlibrary_1.endPoint)("get", "/query", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "find", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.body)((0, sharedlibrary_1.FromObject)("", {})),
    (0, sharedlibrary_1.endPoint)("post", "/insert", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "insert", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.body)((0, sharedlibrary_1.FromObject)("", {})),
    (0, sharedlibrary_1.query)("insert", "boolean", { desc: "insert if not exist" }),
    (0, sharedlibrary_1.endPoint)("post", "/update", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "update", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.query)("flush", "boolean"),
    (0, sharedlibrary_1.query)("key", "strarray", { subtype: "string" }),
    (0, sharedlibrary_1.endPoint)("delete", "/deletekey", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "deleteByKey", null);
__decorate([
    (0, sharedlibrary_1.param)("table", "string", { required: true }),
    (0, sharedlibrary_1.param)("schema", "string", { required: true }),
    (0, sharedlibrary_1.param)("connect", "string", { required: true }),
    (0, sharedlibrary_1.query)("query", "strarray", { subtype: "string", desc: `({field}) ${sharedlibrary_1.OP.join(",")} ({value})` }),
    (0, sharedlibrary_1.endPoint)("delete", "/deleteCriteria", { tag: "Entities" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "deleteCriteria", null);
