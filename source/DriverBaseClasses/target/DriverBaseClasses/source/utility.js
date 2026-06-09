"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.SYSTEM_KEY = void 0;
exports.getCodeClassName = getCodeClassName;
exports.QStr = QStr;
exports.GetActualType = GetActualType;
exports.GetColumnDef = GetColumnDef;
exports.getData = getData;
exports.getCriteria = getCriteria;
exports.transformOp = transformOp;
exports.getValueToType = getValueToType;
exports.filterArray = filterArray;
exports.GetDataById = GetDataById;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const dotenv_1 = require("dotenv");
const utility_1 = require("./database/utility");
const root_1 = require("./root");
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const worker_threads_1 = require("worker_threads");
(0, dotenv_1.config)({ path: ".env" });
exports.SYSTEM_KEY = process.env.SYSTEM_KEY || "";
const logger = (0, sharedlibrary_1.getLog)("local");
function getCodeClassName(s) {
    return (0, sharedlibrary_1.replaceAll)(s, ",", "").split(" ").join("_");
}
function QStr(s) {
    return s.trim().indexOf(" ") >= 0 ? `"${s}"` : s;
}
function GetActualType(c) {
    switch (c.type) {
        case "number":
        case "integer":
        case "boolean": return c.type;
        case "date": return `Date`;
        case "dropdown":
        case "string": return "string";
        case "options": return `string[]`;
        case "complex": return `any`;
    }
}
function GetColumnDef(c) {
    const cname = c.name; //.indexOf(" ")>=0?`"${c.name}"`:c.name;
    const isPK = c.isPK ? "true" : "false";
    switch (c.type) {
        case "boolean": return `new ColumnBoolean("${cname}", ${isPK},undefined,"${c.alias}")`;
        case "complex": return `new ColumnComplex("${cname}", ${c.options.map(x => GetColumnDef(x)).join("\n,")}, ${c.isPK} ,undefined,"${c.alias}" )`;
        case "date": return `new ColumnDate("${cname}", ${isPK},undefined,"${c.alias}")`;
        case "dropdown": return `new ColumnDropdown("${cname}",${JSON.stringify(c.options)},${isPK},undefined,"${c.alias}")`;
        case "number": return `new ColumnFloat("${cname}", ${isPK},undefined,"${c.alias}")`;
        case "integer": return `new ColumnInteger("${cname}",${isPK},undefined,"${c.alias}")`;
        case "options": return `new ColumnOptions("${cname}",${JSON.stringify(c.options)},${isPK}),undefined,"${c.alias}"`;
        case "string": return `new ColumnString("${cname}", ${c.SubType ? `"${c.SubType}"` : "undefined"}, ${c.MaxLength !== undefined ? c.MaxLength : "undefined"},${isPK},undefined,"${c.alias}")`;
    }
    return `new ColumnString("${c.name}", undefined,undefined,${isPK},undefined, "${c.alias}")`;
}
function getData(entity, _data, noMask) {
    return entity.reduce((p, c) => {
        var d = _data[c.name];
        if (d !== null && d !== undefined) {
            try {
                switch (c.type) {
                    case "boolean":
                        p[c.name] = typeof d === "boolean" ? d : (d === "true" || d === "1" || d === 1 ? true : false);
                        break;
                    case "options":
                    case "complex":
                        p[c.name] = typeof d === "string" ? JSON.parse(d) : (d instanceof Date || (0, sharedlibrary_1.isElement)(d)) ? null : d;
                        break;
                    case "date":
                        p[c.name] = (typeof d === "string" || typeof d === "number" || d instanceof Date) ? new Date(d) : null;
                        break;
                    case "integer":
                        p[c.name] = typeof d === "string" ? parseInt(d) : (typeof d === "number" ? Math.floor(d) : 0);
                        break;
                    case "number":
                        p[c.name] = typeof d === "string" ? parseFloat(d) : (typeof d === "number" ? d : 0);
                        break;
                    case "string": if (!noMask && c.SubType === "password" && d.toString().startsWith("\t")) {
                        p[c.name] = (0, sharedlibrary_1.decrypt)(new Buffer(d.toString().substring(1), "base64"), sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_SECRET);
                        break;
                    }
                    default: p[c.name] = d === null || d === undefined ? null : `${d}`;
                }
            }
            catch (e) {
                logger.error(e);
                p[c.name] = null;
            }
        }
        return p;
    }, {});
}
function getCriteria(s) {
    const cOP = [...sharedlibrary_1.OP, "@@"];
    const k = cOP.map(x => s.indexOf(x)).filter(u => u >= 0).sort((a, b) => a - b)[0];
    if (k === undefined)
        return null;
    const X = s.substring(k);
    return cOP.reduce((p, x) => {
        if (p)
            return p;
        if (X.startsWith(x)) {
            const field = s.substring(0, k);
            const op = x;
            const value = s.substring(k + x.length);
            if (op === "@@") {
                return [field, ["@@", value.split(",")]];
            }
            return [field, [op, value]];
        }
        return p;
    }, null);
}
function transformOp(op) {
    switch (op) {
        case "!=": return "$ne";
        case "<": return "$lt";
        case "<=": return "$lte";
        case "=": return "$eq";
        case ">": return "$gt";
        case ">=": return "$gte";
        case "~": return "$like";
    }
    throw new Error("invalid code");
}
function getValueToType(d, s) {
    switch (d) {
        case "arrayModel":
        case "complexModel": throw new Error("wrong type");
        case "boolean": return s === "Y" || s === "y" || s === "1";
        case "date": return new Date(s);
        case "integer": return parseInt(s);
        case "number": return parseFloat(s);
    }
    return s;
}
function filterArray(data, criteria) {
    if (!criteria)
        return data.slice(0);
    return data.filter(c => (0, utility_1.filterCondition)(c, criteria));
}
function GetDataById(query, folder, entity, callback, newColumn) {
    return new Promise((res, rej) => {
        var _a;
        try {
            if (((_a = query.criteria) === null || _a === void 0 ? void 0 : _a.key) === "id" && query.criteria.doc.key === "$eq" && `${query.criteria.doc.doc}`.startsWith("#")) {
                const fn = `${query.criteria.doc.doc}`.substring(1);
                ;
                fs_1.default.readFile(path_1.default.join("./config", folder, fn), { encoding: "utf-8" }, (err, data) => {
                    if (data) {
                        try {
                            return res({ data: [callback(`#${fn}`, data)], count: 1 });
                        }
                        catch (ex) {
                            logger.error(ex);
                            rej(ex);
                        }
                    }
                    else {
                        entity.read(query, newColumn).then(res).catch(rej);
                    }
                });
            }
            else {
                const fp = path_1.default.join("./config", folder);
                fs_1.default.readdir(fp, (err, dir) => {
                    const y = (dir || []);
                    (y.length ? Promise.all(dir.map(fn => new Promise((r1, rj) => {
                        fs_1.default.readFile(path_1.default.join(fp, fn), { encoding: "utf-8" }, (err, data) => {
                            if (data) {
                                try {
                                    return r1(callback(`#${fn}`, data));
                                }
                                catch (ex) {
                                    logger.error(ex);
                                    r1(null);
                                }
                            }
                        });
                    }))) : Promise.resolve([null])).then(a => {
                        entity.read({}, newColumn).then(k => {
                            const y = k.data.concat(a.filter(x => x));
                            const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, ".."), "database_utility/code_filter.js"), {
                                workerData: { data: y, criteria: query },
                                env: process.env
                            });
                            worker.on("message", (data) => {
                                worker.terminate().finally(() => {
                                    res({
                                        data: data.data, count: data.count
                                    });
                                });
                            });
                            worker.on("error", (err) => {
                                worker.terminate().finally(() => {
                                    rej(err);
                                });
                            });
                        });
                    });
                });
            }
        }
        catch (ex) {
            logger.error(ex);
            rej(ex);
        }
    });
}
