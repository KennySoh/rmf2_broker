"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.TypePipeline = exports.OrionDataModel = exports.EventDataModel = exports.YamlModel = void 0;
exports.initiate = initiate;
exports.getModel = getModel;
const drivers_1 = require("@rmf/drivers");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const _1 = require(".");
const driver = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_DB_NAME;
const schema = sharedlibrary_1.SYSTEM_CONSTANT.DB_SCHEMA;
class YamlModel extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "OrionYamlModel", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true),
            new sharedlibrary_1.ColumnString("description", "multiline", undefined, false),
            new sharedlibrary_1.ColumnString("filename", "string", 260, false),
            new sharedlibrary_1.ColumnString("fileData", "multiline", undefined, false)
        ]);
        YamlModel.instance = this;
    }
    read(query, newColumn, system) {
        if (system) {
            return (0, drivers_1.GetDataById)(query, "models", this, (id, data) => {
                return {
                    id, description: "", filename: id, fileData: data, CreatedBy: "-", UpdatedBy: "-", CreationTime: new Date(), UpdateTime: new Date()
                };
            }, newColumn);
        }
        return super.read(query, newColumn);
    }
}
exports.YamlModel = YamlModel;
class EventDataModel extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "EventDataModel", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true),
            new sharedlibrary_1.ColumnString("description", "multiline", undefined, false),
            new sharedlibrary_1.ColumnComplex("data", [])
        ]);
        EventDataModel.instance = this;
    }
    read(query, newColumn, system) {
        return super.read(query, newColumn);
    }
}
exports.EventDataModel = EventDataModel;
class OrionDataModel extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "OrionDataModel", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true),
            new sharedlibrary_1.ColumnString("description", "multiline", undefined, false),
            new sharedlibrary_1.ColumnString("modelName", "string", 260),
            new sharedlibrary_1.ColumnComplex("data", []),
            new sharedlibrary_1.ColumnOptions("context", [])
        ]);
        OrionDataModel.instance = this;
    }
    read(query, newColumn, system) {
        if (system) {
            return (0, drivers_1.GetDataById)(query, "mapping", this, (id, data) => {
                let curKey = null;
                const o = data.split("\n").map(e => e.trim()).reduce((p, c) => {
                    if (c.startsWith("#") && c.endsWith(":")) {
                        curKey = c.substring(1, c.length - 1).trim().toUpperCase();
                        return p;
                    }
                    if (curKey === null)
                        return p;
                    p[curKey] = p[curKey] || [];
                    p[curKey].push(c);
                    return p;
                }, {});
                return {
                    id, description: "", context: o["CONTEXT"], servicePath: o["SERVICE"][0],
                    data: JSON.parse(o["DATA"].join("\n")), modelName: id, source: o["SOURCE"][0],
                    CreatedBy: "", UpdatedBy: "", CreationTime: new Date(), UpdateTime: new Date()
                };
            }, newColumn);
        }
        return super.read(query, newColumn);
    }
}
exports.OrionDataModel = OrionDataModel;
class TypePipeline extends drivers_1.SystemDataTable {
    constructor(broadcast) {
        super(broadcast, `${driver}`, "DataTypePipeline", schema, false, false, [
            new sharedlibrary_1.ColumnString("id", "string", 128, true, { description: "object type in NGSI-data model", meta: null }),
            new sharedlibrary_1.ColumnOptions("sink", Object.keys((0, _1.getSink)())),
            new sharedlibrary_1.ColumnOptions("context", [])
        ]);
        TypePipeline.instance = this;
    }
    read(query, newColumn, system) {
        if (system) {
            return (0, drivers_1.GetDataById)(query, "types", this, (id, data) => {
                let curKey = null;
                const o = data.split("\n").map(e => e.trim()).reduce((p, c) => {
                    if (c.startsWith("#") && c.endsWith(":")) {
                        curKey = c.substring(1, c.length - 1).trim().toUpperCase();
                        return p;
                    }
                    if (curKey === null)
                        return p;
                    p[curKey] = p[curKey] || [];
                    p[curKey].push(c);
                    return p;
                }, {});
                const SINK = JSON.parse(data);
                return {
                    id, description: "",
                    sink: SINK.sink, context: SINK.context,
                    CreatedBy: "", UpdatedBy: "", CreationTime: new Date(), UpdateTime: new Date()
                };
            }, newColumn);
        }
        return super.read(query, newColumn);
    }
}
exports.TypePipeline = TypePipeline;
class Entities {
    constructor(broadcast) {
        this.EventModel = new EventDataModel(broadcast);
        this.YamlRepository = new YamlModel(broadcast);
        this.OrionDataModel = new OrionDataModel(broadcast);
        this.TypePipeline = new TypePipeline(broadcast);
    }
}
function initiate(broadcast) {
    Entities.instance = new Entities(broadcast);
}
function getModel() { return Entities.instance; }
