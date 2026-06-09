"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.rawTold = rawTold;
exports.ld2raw = ld2raw;
exports.ld2v2 = ld2v2;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const webappmodule_1 = require("@rmf/webappmodule");
function rawTold(data) {
    return Object.entries(data).reduce((p, c) => {
        if (c[0] !== "id" && c[0] !== "type") {
            const k = c[0];
            p[k] = (0, webappmodule_1.getLD)(c[1], undefined);
        }
        return p;
    }, { id: data.id, type: data.type });
}
function ld2raw(data) {
    return Object.entries(data).reduce((p, c) => {
        switch (c[0]) {
            case "type":
            case "id": return p;
            default:
                switch (c[1].type) {
                    case "Relationship":
                    case "Property":
                        if ((0, sharedlibrary_1.isElement)(c[1].value)) {
                            p[c[0]] = c[1].value;
                            return p;
                        }
                        if (Array.isArray(c[1].value)) {
                            const u = c[1].value;
                            p[c[0]] = u.map(x => {
                                if ((0, sharedlibrary_1.isElement)(x))
                                    return x;
                                if (x["@type"])
                                    return x["@value"];
                                return x;
                            });
                            return p;
                        }
                        const tt = c[1].value;
                        if (tt["@type"]) {
                            const d = tt["@value"];
                            p[c[0]] = tt["@type"] === "DateTime" || tt["@type"] === "Date-Time" ? new Date(`${d}`).toString() : null;
                            return p;
                        }
                        p[c[0]] = tt;
                        return p;
                    case "GeoProperty":
                        const y = c[1].value;
                        p[c[0]] = y.coordinates;
                        return p;
                }
        }
        return p;
    }, { id: data.id, type: data.type });
}
function ld2v2(data) {
    return Object.entries(data).reduce((p, c) => {
        const k = c[0];
        switch (k) {
            case "type":
            case "id": return p;
            default:
                switch (c[1].type) {
                    case "Relationship":
                    case "Property":
                        const ya = c[1].value;
                        switch (typeof ya) {
                            case "bigint":
                                p[k] = { type: "Number", value: Number(ya) };
                                break;
                            case "number":
                                p[k] = { type: "Number", value: ya };
                                break;
                            case "string":
                                p[k] = { type: "Text", value: ya };
                                break;
                            case "boolean":
                                p[k] = { type: "Boolean", value: ya };
                                break;
                            case "object":
                                if (Array.isArray(ya)) {
                                    const u = ya.map(x => {
                                        if ((0, sharedlibrary_1.isElement)(x))
                                            return x;
                                        if (x["@type"]) {
                                            return x["@value"];
                                        }
                                        return x;
                                    });
                                    p[k] = { type: "List", value: u };
                                    break;
                                }
                                if (ya["@type"] === "Date-Time" || ya["@type"] === "DateTime") {
                                    p[k] = { type: "DateTime", value: ya["@value"].toString() };
                                }
                                if (ya["@type"] === "NULL") {
                                    p[k] = { type: "Null" };
                                }
                        }
                        return p;
                    case "GeoProperty":
                        const y = c[1].value.coordinates;
                        if (Array.isArray(y) && y.length) {
                            const m = y[0], n = y[1];
                            if (Array.isArray(m)) {
                                const x = m[0];
                                if (Array.isArray(x)) {
                                    const t = x[0];
                                    if (Array.isArray(t)) {
                                        p[k] = { type: "MultiPolygon", coordinates: y };
                                    }
                                    else {
                                        p[k] = { type: "MultiLineString", coordinates: y };
                                    }
                                }
                                else {
                                    p[k] = { type: "LineString", coordinates: y };
                                }
                            }
                            else {
                                p[k] = { type: "Point", coordinates: [y[0], y[1]] };
                            }
                        }
                        return p;
                }
        }
        return p;
    }, { id: data.id, type: data.type });
}
