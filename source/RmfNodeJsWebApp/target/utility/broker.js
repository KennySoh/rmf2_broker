"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getNativeType = getNativeType;
exports.getV2Type = getV2Type;
exports.v2Ld = v2Ld;
exports.getV2 = getV2;
exports.getRaw = getRaw;
exports.getLD = getLD;
exports.UpdateModel = UpdateModel;
exports.isValidSmartDataModel = isValidSmartDataModel;
exports.sending = sending;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const js_yaml_1 = __importDefault(require("js-yaml"));
const defiition_1 = require("../defiition");
const log = (0, sharedlibrary_1.getLog)();
const errConst = undefined; //{type:"None",value:""}
function getDate(v, throwError) {
    if (v instanceof Date)
        return v;
    if (typeof v === "string" || typeof v === "number")
        return new Date(v);
    if (throwError)
        throw new Error("not valid date");
    return null;
}
function getNumber(v, throwError, isInt = false) {
    if (typeof v === "number")
        return isInt ? Math.floor(v) : v;
    if (typeof v === "string") {
        const u = (isInt ? parseInt : parseFloat)(v);
        if (isNaN(u)) {
            if (throwError)
                throw new Error("invalid number");
            return null;
        }
        return u;
    }
    if (throwError)
        throw new Error("invalid number");
    return null;
}
function getCoord(v, throwError) {
    if (Array.isArray(v) && v.length === 2) {
        const n = [getNumber(v[0], throwError), getNumber(v[1], throwError)];
        if (n[0] !== null && n[1] !== null)
            return n;
        if (throwError)
            throw new Error("invalid coordinate");
        return null;
    }
    else {
        try {
            if (typeof v === "string") {
                return getCoord(JSON.parse(v), throwError);
            }
            if (throwError)
                throw new Error("invalid line");
            return null;
        }
        catch (ex) {
            log.warn("unable to convert geo:point");
            return null;
        }
    }
}
function getLine(v, throwError) {
    if (Array.isArray(v)) {
        const u = v.map(u => getCoord(u, throwError));
        if (u.filter(x => x === null).length) {
            if (throwError)
                throw new Error("invalid line");
            return null;
        }
        return u;
    }
    else {
        try {
            if (typeof v === "string") {
                return getLine(JSON.parse(v), throwError);
            }
            if (throwError)
                throw new Error("invalid line");
            return null;
        }
        catch (ex) {
            if (throwError)
                throw new Error("invalid line");
            return null;
        }
    }
}
function getMultiLine(v, throwError) {
    if (Array.isArray(v)) {
        const u = v.map(u => getLine(u, throwError));
        if (u.filter(x => x === null).length) {
            if (throwError)
                throw new Error("invalid polygon");
            return null;
        }
        return u;
    }
    else {
        try {
            if (typeof v === "string") {
                return getMultiLine(JSON.parse(v), throwError);
            }
            if (throwError)
                throw new Error("invalid polygon");
            return null;
        }
        catch (ex) {
            log.warn("unable to convert geo:polygon");
            return null;
        }
    }
}
function getNativeType(v) {
    switch (typeof (v)) {
        case "string": return "string";
        case "bigint": return "integer";
        case "number": return "number";
        case "boolean": return "boolean";
        case "object": {
            if (v instanceof Date)
                return "date";
            if (Array.isArray(v))
                return "array";
            return "object";
        }
        default: throw new Error("invalid element");
    }
}
function getV2Type(v) {
    switch (typeof (v)) {
        case "string": return "Text";
        case "bigint": return "Number";
        case "number": return "Number";
        case "boolean": return "Boolean";
        case "object": {
            if (v instanceof Date)
                return "DateTime";
            if (Array.isArray(v))
                return "List";
            return "StructuredValue";
        }
        default: throw new Error("invalid element");
    }
    return "Null";
}
function v2Ld(v) {
    const meta = Object.entries(v.metadata || {}).reduce((p, c) => {
        if ((0, sharedlibrary_1.isElement)(c[1])) {
            p[c[0]] = c[1];
        }
        else {
            const d = c[1];
            if (d.type !== "Null")
                p[c[0]] = d.value;
        }
        return p;
    }, {});
    switch (v.type) {
        case "Text": if (v.value.startsWith("urn:"))
            return Object.assign(meta, { type: "Relationship", value: `${v.value}` });
        case "Number":
        case "Boolean": return Object.assign(meta, { type: "Property", value: v.value });
        case "DateTime": return Object.assign(meta, { type: "Property", value: { "@type": "DateTime", "@value": v.value } });
        case "LineString":
        case "MultiLineString":
        case "MultiPoint":
        case "MultiPolygon":
        case "Point":
        case "Polygon": return Object.assign(meta, { type: "GeoProperty", value: v });
        case "geo:json":
        case "geo:line":
        case "geo:point":
        case "geo:polygon":
        case "geo:box":
            return Object.assign(meta, { type: "GeoProperty", value: v.value });
    }
    return Object.assign(meta, { type: "Property", value: { "@type": "NULL", "@value": "" } });
}
function getV2(v, type, throwError = false) {
    if (v === null)
        return { type: "Null" };
    type = type || getNativeType(v);
    switch (type) {
        case "string": return { type: "Text", value: v ? `${v}` : "" };
        case "boolean": return { type: "Boolean", value: !!v };
        case "number":
        case "integer": {
            const u = getNumber(v, throwError, type === "integer");
            return u ? { type: "Number", value: u } : { type: "Null" };
        }
        case "object": {
            return { type: "StructuredValue", value: typeof v !== "object" || (v instanceof Date || Array.isArray(v)) ? {} : v };
        }
        case "geoPoint": {
            const u = getCoord(v, throwError);
            return u ? { type: "geo:point", value: { type: "Point", coordinates: u } } : { type: "Null" };
        }
        case "getMultiPt":
        case "geoLine": {
            const u = getLine(v, throwError);
            return u ? { type: "geo:line", value: { type: type === "getMultiPt" ? "LineString" : "MultiPoint", coordinates: u } } : { type: "Null" };
        }
        case "geoPoly":
        case "geoMultiLine": {
            const u = getMultiLine(v, throwError);
            return u ? { type: "geo:json", value: { type: type === "geoMultiLine" ? "MultiLineString" : "Polygon", coordinates: u } } : { type: "Null" };
        }
        case "array": {
            if (!Array.isArray(v)) {
                if (throwError)
                    throw new Error("object not array");
                return { type: "List", value: [] };
            }
            const u = v.map(x => x instanceof Date ? x.toISOString() : x);
            return { type: "List", value: u };
        }
        case "date": {
            const u = getDate(v, throwError);
            if (u)
                return { type: "DateTime", value: u.toISOString() };
            if (throwError)
                throw new Error("object not date");
            return { type: "Null" };
        }
        default: return { type: "Null" };
    }
}
function getRaw(v, type, throwError = false) {
    if (v === null)
        return null;
    switch (type) {
        case "string": return v ? `${v}` : "";
        case "boolean": return !!v;
        case "integer":
        case "number": return getNumber(v, throwError, type === "integer");
        case "object": return typeof v === "object" && !(v instanceof Date) && !(Array.isArray(v)) ? v : {};
        case "array": return Array.isArray(v) ? v : [];
        case "date": return getDate(v, throwError);
        case "geoPoint": return getCoord(v, throwError);
        case "geoLine":
        case "getMultiPt": return getLine(v, throwError);
        case "geoPoly":
        case "geoMultiLine": return getMultiLine(v, throwError);
        default: return null;
    }
}
function getLD(v, type, throwError = false) {
    const NULL = { type: "Property", value: { "@type": "NULL", "@value": "" } };
    if (v === null)
        return NULL;
    type = type || getNativeType(v);
    switch (type) {
        case "string": return { type: "Property", value: v ? `${v}` : "" };
        case "boolean": return { type: "Property", value: !!v };
        case "integer":
        case "number": {
            const u = getNumber(v, throwError, type === "integer");
            return u === null ? NULL : { type: "Property", value: u };
        }
        case "object": return { type: "Property", value: typeof v !== "object" || (v instanceof Date || Array.isArray(v)) ? {} : v };
        case "array":
            if (!Array.isArray(v)) {
                if (throwError)
                    throw new Error("object not array");
                return { type: "Property", value: [] };
            }
            const u = v.map(x => x instanceof Date ? x.toISOString() : x);
            return { type: "Property", value: u };
        case "geoPoint": {
            const u = getCoord(v, throwError);
            return u ? { type: "GeoProperty", value: { type: "Point", coordinates: u } } : NULL;
        }
        case "getMultiPt":
        case "geoLine": {
            const u = getLine(v, throwError);
            return u ? { type: "GeoProperty", value: { type: type === "getMultiPt" ? "MultiPoint" : "LineString", coordinates: u } } : NULL;
        }
        case "geoPoly":
        case "geoMultiLine": {
            const u = getMultiLine(v, throwError);
            return u ? { type: "GeoProperty", value: { type: type === "geoMultiLine" ? "MultiLineString" : "Polygon", coordinates: u } } : NULL;
        }
        case "date": {
            const u = getDate(v, throwError);
            return u ? { type: "Property", value: { "@type": "DateTime", "@value": u } } : NULL;
        }
        default:
            return NULL;
    }
}
function UpdateModel(m, row, mode = "raw", root = true) {
    let func = mode === "v2" ? getV2 : (mode === "ld" ? getLD : getRaw);
    const NULL = { type: "Property", value: { "@type": "NULL", "@value": "" } };
    //const NULL=mode==="ld"?"":null
    const nullConst = mode === "v2" ? { type: "Null" } : (mode === "ld" ? { type: "Property", value: NULL } : null);
    return Object.entries(m).reduce((p, c) => {
        try {
            if (c[1].info === null) {
                if (nullConst !== undefined)
                    p[c[0]] = nullConst;
                return p;
            }
            switch (typeof c[1].info) {
                case "function":
                    try {
                        const a = c[1].info(row, defiition_1.FuncParam.inst);
                        const b = a === null ? nullConst : a;
                        if (b !== undefined)
                            p[c[0]] = b;
                    }
                    catch (ex) {
                        if (errConst !== undefined)
                            p[c[0]] = errConst;
                    }
                    break;
                default: p[c[0]] = UpdateModel(c[1].info, row, mode, false);
            }
            if (root && (c[0] === "id" || c[0] === "type"))
                return p;
            if (mode === "v2") {
                const x = Object.entries(c[1].meta).map(x => {
                    return [x[0], x[1](row, defiition_1.FuncParam.inst)];
                });
                if (x.length) {
                    p[c[0]] = Object.assign({ metadata: x.reduce((p, c) => {
                            const a = c[1];
                            const b = a === null ? nullConst : a;
                            if (b !== undefined)
                                p[c[0]] = b;
                            return p;
                        }, {}) }, func(p[c[0]], c[1].type));
                }
                else {
                    p[c[0]] = func(p[c[0]], c[1].type);
                    return p;
                }
            }
            if (mode === "ld") {
                const x = Object.entries(c[1].meta).map(x => {
                    return [x[0], x[1](row, defiition_1.FuncParam.inst)];
                });
                p[c[0]] = x.reduce((p, c) => {
                    const a = c[1];
                    const b = a === null ? nullConst : a;
                    if (b !== undefined)
                        p[c[0]] = b;
                    return p;
                }, func(p[c[0]], c[1].type));
                return p;
            }
            return p;
        }
        catch (ex) {
            console.log(c);
            console.log(ex);
            throw ex;
        }
    }, {});
}
function isValidSmartDataModel(str) {
    try {
        const x = js_yaml_1.default.load(str);
        const keys = Object.keys(x);
        if (keys.length !== 1 || typeof keys[0] !== "string")
            return false;
        const props = x[keys[0]].properties;
        if (typeof props !== "object")
            return false;
        if (Array.isArray(props))
            return false;
        const _p = props;
        const ok = Object.entries(_p).reduce((p, c) => p && !!c[1].type, true);
        return ok || "type is not defined in all data models";
    }
    catch (ex) {
        return false;
    }
}
function sending(data, context, path, pipeline, stack = 0) {
    return new Promise(Res => {
        const _temp = data.splice(0, data.length);
        if (_temp.length === 0)
            return Res();
        new Promise((res, rej) => {
            const temp = pipeline ? _temp : _temp.filter((x) => typeof x === "object" && typeof x["type"] === "string");
            if (temp.length !== _temp.length)
                log.warn("Some data from are filtered");
            if (pipeline) {
                const url = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/context/pipedb`;
                log.debug("emitting data  (", temp.length, `) to ${url}`);
                if (temp.length === 0)
                    return res();
                fetch(url, {
                    method: "post", body: JSON.stringify({ pipeline, data: temp, context: context || [], servicePath: path }),
                    headers: { "Content-Type": "application/json" }
                }).then(e => {
                    if (e.status === 200)
                        return res();
                    log.error("unable to emit event", e);
                    rej();
                }).catch((ex) => {
                    log.error("unable to emit event", ex);
                    rej();
                });
            }
            else {
                //{data:any[],servicePath?:string,modelName?:string,context?:string[]}>
                const url = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/context/event`;
                //{data:any[],servicePath?:string,modelName?:string,context?:string[]}>
                fetch(url, {
                    method: "post", body: JSON.stringify({ data: temp, context: context || [], servicePath: path }),
                    headers: { "Content-Type": "application/json" }
                }).then(e => {
                    if (Math.floor(e.status / 100) === 2)
                        return res();
                    e.text().then(txt => {
                        log.error("unable to emit event2", txt, e.status);
                        rej();
                    });
                }).catch((ex) => {
                    log.error("unable to emit event1", ex);
                    rej();
                });
            }
        }).then(() => {
            if (stack > 10 || data.length)
                return Res();
            return sending(data, context, path, pipeline, stack + 1).finally(() => {
                Res();
            });
        }).catch(() => {
            if (stack > 10 || data.length)
                return Res();
            return sending(data, context, path, pipeline, stack + 1).finally(() => {
                Res();
            });
        });
    });
}
