"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getFunc = getFunc;
exports.ProcessYamlNode = ProcessYamlNode;
exports.GetConfigMap = GetConfigMap;
exports.ConvertExecutableMap = ConvertExecutableMap;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const uuid_1 = require("uuid");
const local = (0, sharedlibrary_1.getLog)("local");
function getFunc(s, type) {
    try {
        if (s === null)
            return null;
        if (typeof s === "string") {
            if (s.startsWith("[") && s.endsWith("]")) {
                return (data, FuncParam) => data[s.substring(1, s.length - 1)];
            }
            if (s.startsWith("=@")) {
                return new Function("data", "sys", s.substring(2));
            }
            if (s.startsWith("=")) {
                return new Function("data", "sys", "return " + s.substring(1));
            }
        }
        if (type === "date") {
            return () => typeof s === "boolean" ? null : new Date(s).toISOString();
        }
        if (type === "boolean") {
            return () => !!s;
        }
        return (data) => s;
    }
    catch (ex) {
        local.error(s);
        throw ex;
    }
}
function ProcessYamlNode(d, key, isNew) {
    var _a, _b;
    const yk = isNew ? `[${key}]` : null;
    switch (d.type) {
        case "boolean":
        case "integer":
        case "number": return { type: d.type, info: yk, typeName: d.type, remark: "expected return " + d.type };
        case "object":
            if (d["x-ngsi"].type === "GeoProperty") {
                const e = d;
                switch ((_b = (_a = e.properties) === null || _a === void 0 ? void 0 : _a.type) === null || _b === void 0 ? void 0 : _b.enum[0]) {
                    case "Point": return {
                        type: "geoPoint", typeName: "", info: "=[0,0]", remark: "expected return [number,number]"
                    };
                    case "LineString": return {
                        type: "geoLine", typeName: "", info: "=[]", remark: "expected return [number,number][]"
                    };
                    case "MultiPoint":
                        return {
                            type: "geoMultiLine", typeName: "", info: "=[]", remark: "expected return [number,number][]"
                        };
                    case "Polygon":
                        return {
                            type: "geoPoly", typeName: "", info: "=[]", remark: "expected return [number,number][][]"
                        };
                    case "MultiLineString": return {
                        type: "geoPoly", typeName: "", info: "=[]", remark: "expected return [number,number][][]"
                    };
                }
            }
            return { type: d.type, typeName: d.type, info: Object.entries(d.properties).reduce((x, y) => {
                    x[y[0]] = ProcessYamlNode(y[1], y[0], isNew);
                    x[y[0]].type = (0, sharedlibrary_1.fixType)(x[y[0]].type) || x[y[0]].type;
                    return x;
                }, {}) };
        case "array":
            if (d.items.type !== "object") {
                return { type: d.type, typeName: d.type, subtype: d.items.type === "array" ? "string" : d.items.type || "string", info: yk, remark: `expected return ${d.items.type === "array" ? "string" : d.items.type}` };
            }
            return { typeName: undefined, type: d.type, subtype: "object", info: Object.entries(d.items.properties).reduce((x, y) => {
                    x[y[0]] = ProcessYamlNode(y[1], y[0], isNew);
                    x[y[0]].type = (0, sharedlibrary_1.fixType)(x[y[0]].type) || x[y[0]].type;
                    return x;
                }, {}) };
        case undefined:
            const t = (d.anyOf || d.oneOf || []).map(x => ProcessYamlNode(x, key, isNew));
            const yt = (t[0].type !== "object") ? t[0].type : "string";
            if (yt === "array")
                return { type: "array", subtype: "string", info: null };
            return { type: yt, info: yk, typeName: yt };
        case "string":
        default:
            const e = d;
            if (e.format === "date-time") {
                return { type: "date", info: yk, typeName: d.type };
            }
            return { type: "string", info: yk, typeName: d.type };
    }
}
function GetConfigMap(v) {
    var _a, _b;
    const mapping = Object.entries(v).reduce((p, cz) => {
        p[cz[0]] = ConvertExecutableMap(cz[1]);
        return p;
    }, {});
    if (!("type" in mapping))
        mapping["type"] = {
            type: "string", info: () => "orion_data", typeName: undefined, meta: {}
        };
    if (!("id" in mapping)) {
        const func = (_b = (_a = mapping["type"]).info) === null || _b === void 0 ? void 0 : _b.call(_a);
        mapping["id"] = {
            type: "string", info: () => `${func()}_${(0, uuid_1.v4)()}`, typeName: undefined, meta: {}
        };
    }
    return mapping;
}
function ConvertExecutableMap(d) {
    const meta = Object.entries(d.meta || {}).reduce((p, c) => {
        const y = getFunc(c[1], "string");
        if (y)
            p[c[0]] = y;
        return p;
    }, {});
    switch (d.type) {
        case "array": {
            switch (d.subtype) {
                case "object": return { typeName: d.typeName, type: "array", subtype: "object", info: typeof d.info === "string" ? (getFunc(d.info, "any") || ((data) => { return data; })) : Object.entries(d.info).reduce((p, c) => {
                        p[c[0]] = ConvertExecutableMap(c[1]);
                        return p;
                    }, {}), meta };
            }
            return { typeName: d.typeName, type: "array", subtype: d.subtype, info: getFunc(d.info, d.subtype), meta };
        }
        case "object":
            return { type: "object", typeName: d.typeName, info: typeof d.info === "string" ? (getFunc(d.info, "any") || ((data) => { return data; })) : Object.entries(d.info).reduce((p, c) => {
                    p[c[0]] = ConvertExecutableMap(c[1]);
                    return p;
                }, {}), meta };
        case "geoLine":
        case "geoMultiLine":
        case "geoPoint":
        case "geoPoly":
        case "getMultiPt":
        default: return { type: d.type, typeName: d.typeName, info: getFunc(d.info, d.type), meta };
    }
    throw new Error("");
}
