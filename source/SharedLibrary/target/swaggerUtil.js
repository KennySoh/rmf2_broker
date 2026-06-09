"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DefaultSwaggerHeader = exports.SwaggerManager = exports.endPoint = exports.body = exports.response = exports.query = exports.param = exports.header = exports.cookie = exports.FromObject = exports.isSimpleModel = exports.isComplexModel = exports.HasComplex = exports.HasFile = exports.METHOD_CONST = exports.VALID_CODE = exports.SwaggerType = exports.SwaggerElemType = void 0;
const utility_1 = require("./utility");
const crypto_1 = require("crypto");
exports.SwaggerElemType = ["string", "number", "integer", "boolean"];
exports.SwaggerType = [...exports.SwaggerElemType, "file"];
//#endregion
//#region INTERNAL
exports.VALID_CODE = ["200", "204", "404", "403", "401", "500"];
exports.METHOD_CONST = ["get", "post", "delete", "patch", "put"];
//const opt = { header, query, param, body: request.body } ;
function Flatten(body, key) {
    if (isComplexModel(body))
        throw new Error("joint model cannot be flatten");
    if (body.type === "array")
        throw new Error("cannot flatten array");
    const y = Object.entries(body.subType || {}).reduce((x, y) => {
        if (isComplexModel(y[1]))
            throw new Error("joint model cannot be flattened");
        if (isSimpleModel(y[1])) {
            return Object.assign(x, Flatten(y[1], key ? `${key}.${y[0]}` : y[0]).subType);
        }
        x[key === null ? y[0] : `${key}.${y[0]}`] = y[1];
        return x;
    }, {});
    const temp = Object.assign({}, body);
    temp.subType = y;
    temp.name = body.name;
    return temp;
}
function toType(obj) {
    if (Array.isArray(obj))
        return "array";
    if ((0, utility_1.isElement)(obj)) {
        switch (typeof (obj)) {
            case "bigint": return "integer";
            case "boolean": return "boolean";
            case "number": return "number";
            case "string": return "string";
        }
    }
    return "object";
}
function getEndPoint(target, key, descriptor) {
    var _a, _b;
    const m = descriptor.value["meta"];
    if (!m)
        throw new Error("End point is not defined");
    const [method, url] = m;
    const ep = (_b = (_a = target._endpoints) === null || _a === void 0 ? void 0 : _a[key + "@" + url]) === null || _b === void 0 ? void 0 : _b[method];
    if (!ep)
        throw new Error(`end point <${method}> ${url} is not defined`);
    return ep;
}
function setElemParams(name, type, callback, meta) {
    return function (target, propertyKey, descriptor) {
        const ep = getEndPoint(target, propertyKey, descriptor);
        callback(ep, { name, type, description: meta === null || meta === void 0 ? void 0 : meta.desc, required: meta === null || meta === void 0 ? void 0 : meta.required, enum: meta === null || meta === void 0 ? void 0 : meta.opts });
    };
}
function setComponent(model, expand, useForm, schema) {
    var _a, _b, _c, _d;
    switch (model.mode) {
        case "anyOf":
        case "oneOf": return {
            type: "object",
            [model.mode]: model.type.map(x => setComponent(x, expand, useForm, schema))
        };
        default: {
            const tt = typeof model.type === "string" ? model.type : model.type.type;
            switch (tt) {
                case "array":
                    if (!expand && ((_a = model.name) === null || _a === void 0 ? void 0 : _a.length) && schema) {
                        schema(model.name, model);
                        return { $ref: `#/components/schemas/${model.name}` };
                    }
                    else {
                        if (((_b = model.name) === null || _b === void 0 ? void 0 : _b.length) && schema) {
                            schema(model.name, model);
                        }
                        return {
                            type: "object",
                            properties: setProps(model.subType || {}, expand, useForm, schema),
                        };
                    }
                case "object": {
                    if (!expand && ((_c = model.name) === null || _c === void 0 ? void 0 : _c.length) && schema) {
                        schema(model.name, model);
                        return { $ref: `#/components/schemas/${model.name}`, example: {} };
                    }
                    if (model.subType) {
                        if (((_d = model.name) === null || _d === void 0 ? void 0 : _d.length) && schema) {
                            schema(model.name, model);
                        }
                        return {
                            type: model.type,
                            properties: setProps(model.subType || {}, expand, useForm, schema)
                        };
                    }
                    else {
                        return { $ref: `#/components/schemas/${model.name}` };
                    }
                }
                case "strarray": return { type: "array", items: { type: typeof model.subType === "string" ? { type: model.subType } : model.subType, enum: model.enum, required: model.required, example: model.example, description: model.description } };
                default: {
                    const xm = model;
                    if (xm) {
                        return Object.assign(typeof model.type === "string" ? { type: model.type } : model.type, {
                            description: model.description, required: !!model.required, enum: xm.enum, example: xm.example, aa: 1
                        });
                    }
                    throw new Error("uncaught exception");
                }
            }
        }
    }
    return "";
}
function setProps(config, expand, useForm, schema) {
    return Object.entries(config).reduce((p, x) => {
        if (isComplexModel(x[1])) {
            p[x[0]] = setComponent(x[1], expand, useForm, schema);
            return p;
        }
        const temp = x[1];
        switch (temp.type) {
            case "array":
                p[x[0]] = { type: "array", items: setComponent(temp, expand, useForm, schema) };
                return p;
            case "object":
                p[x[0]] = setComponent(x[1], expand, useForm, schema);
                return p;
            case "strarray":
                p[x[0]] = {
                    type: "array", items: { type: x[1].subType }
                };
                return p;
            default:
                p[x[0]] = typeof temp.type === "string" ? { type: temp.type } : temp.type;
                p[x[0]].enum = temp.enum;
        }
        return p;
    }, {});
}
function drawExample(obj) {
    var _a;
    if (!obj)
        return {};
    switch (obj.mode) {
        case "anyOf":
        case "oneOf": return drawExample(obj.type[0]);
    }
    if (obj.example)
        return obj.example;
    switch (obj.type) {
        case "string": {
            let txt = ((_a = obj.enum) === null || _a === void 0 ? void 0 : _a[0]) || "string";
            if (obj.required)
                txt = txt + " ?";
            return obj.example || txt;
        }
        case "boolean": return !!obj.required;
        case "integer":
        case "number": return obj.required ? 1 : 0;
        case "strarray": return ["string"];
        case "file": return obj.example || (obj.required ? "string" : "string?");
        case "object": return obj.example ? obj.example : Object.entries(obj.subType || {}).reduce((x, y) => {
            x[y[0]] = drawExample(y[1]);
            return x;
        }, {});
        case "array": return obj.example ? obj.example : [Object.entries(obj.subType || {}).reduce((x, y) => {
                x[y[0]] = drawExample(y[1]);
                return x;
            }, {})];
    }
    const ty = typeof obj.type === "string" ? { type: obj.type } : obj.type;
    switch (ty.type) {
        case "string": return ty.format === "date-time" ? new Date().toISOString() : (obj.required ? "string" : "string?");
        case "integer":
        case "number": return 0;
    }
    return {};
}
//#endregion
function HasFile(model) {
    if (isComplexModel(model)) {
        return model.type.reduce((p, c) => p || HasFile(c), false);
    }
    if (isSimpleModel(model)) {
        return Object.values(model.subType || {}).reduce((p, c) => p || HasFile(c), false);
    }
    const t = typeof model.type === "string" ? model.type : model.type.type;
    return t === "file";
}
exports.HasFile = HasFile;
function HasComplex(model) {
    if (isComplexModel(model)) {
        return true;
    }
    if (isSimpleModel(model)) {
        return Object.values(model.subType || {}).reduce((p, c) => p || HasComplex(c), false);
    }
    return false;
}
exports.HasComplex = HasComplex;
function isComplexModel(obj) {
    return obj.mode === "anyOf" || obj.mode === "oneOf";
}
exports.isComplexModel = isComplexModel;
function isSimpleModel(obj) {
    if (isComplexModel(obj))
        return false;
    return obj.type === "array" || obj.type === "object";
}
exports.isSimpleModel = isSimpleModel;
function FromObject(name, obj) {
    if (name.length === 0)
        name = (0, crypto_1.randomUUID)();
    if ((0, utility_1.isElement)(obj)) {
        const u = toType(obj); //as typeof SwaggerElemType[number];
        if (u === "object") {
            return { name, type: { type: "string", format: "date-time" }, required: false, example: obj };
        }
        const k = {
            name: name,
            type: u,
            required: false,
            example: obj
        };
        return k;
    }
    if (Array.isArray(obj)) {
        const itm = obj.filter(x => x !== null && x !== undefined)[0];
        if (itm === undefined)
            return {
                name: name,
                type: "strarray",
                subType: "string",
                mode: undefined
            };
        let u = toType(obj[0]);
        if (u === "array")
            throw new Error("nested array not supported");
        if (u === "file")
            u = "string";
        function temp() {
            const ut = typeof itm;
            switch (ut) {
                case "bigint": return { name, mode: "", type: "integer" };
                case "number":
                case "string":
                case "boolean": return { name, mode: "", type: ut };
                case "object":
                    if (itm instanceof Date) {
                        return { name, mode: "", type: { type: "string", "format": "date-time" } };
                    }
                    return { name, mode: "", type: ut, example: itm, subType: Object.entries(itm).reduce((p, c) => {
                            p[c[0]] = FromObject("", c[1]);
                            return p;
                        }, {})
                    };
                default: throw new Error("undetected type");
            }
        }
        const x = temp();
        if (x.type === "object") {
            return {
                type: "array", mode: "", subType: x.subType, name, example: obj
            };
        }
        const m = {
            type: "strarray", mode: "", name: "", subType: x, example: obj
        };
        return m;
    }
    const y = Object.entries(obj).reduce((p, c) => {
        p[c[0]] = FromObject(c[0], c[1]);
        return p;
    }, {});
    return {
        name,
        mode: "",
        type: "object",
        subType: y,
        example: obj
    };
}
exports.FromObject = FromObject;
function cookie(name, type, meta) {
    return setElemParams(name, type, (ep, param) => {
        ep.cookie = ep.cookie || [];
        ep.cookie.push(param);
    }, meta);
}
exports.cookie = cookie;
function header(name, type, meta) {
    return setElemParams(name, type, (ep, param) => {
        ep.header = ep.header || [];
        ep.header.push(param);
    }, meta);
}
exports.header = header;
function param(name, type = "string", meta) {
    const y = setElemParams(name, type, (ep, param) => {
        ep.param = ep.param || [];
        ep.param.push(param);
    }, meta);
    return y;
}
exports.param = param;
function query(name, type, meta) {
    if (type === "strarray") {
        if (!meta)
            throw new Error("Query parameter require subtype for str_array main type");
        const cmeta = meta;
        return function (target, propertyKey, descriptor) {
            const ep = getEndPoint(target, propertyKey, descriptor);
            ep.query = ep.query || [];
            const opt = cmeta.options;
            const Q = {
                name,
                type: "strarray",
                description: typeof cmeta.desc === "function" ? cmeta.desc(target) : cmeta.desc,
                enum: typeof opt === "function" ? opt(target) : opt,
                required: meta === null || meta === void 0 ? void 0 : meta.required,
                mode: "",
                subType: cmeta.subtype
            };
            ep.query.push(Q);
        };
    }
    else {
        return setElemParams(name, type, (ep, param) => {
            param.enum = meta === null || meta === void 0 ? void 0 : meta.options;
            ep.query = ep.query || [];
            ep.query.push(param);
        });
    }
}
exports.query = query;
function response(code, response, description, header) {
    return function (target, propertyKey, descriptor) {
        const ep = getEndPoint(target, propertyKey, descriptor);
        const e2 = ep.response[code];
        if (!e2)
            return;
        const msg = e2[1];
        e2[0] = e2[0] || {};
        const isText = typeof response === "string";
        const h = isText ? "text/plain" : "application/json";
        const e1 = e2[0][h];
        if (e1) {
            const rep = e1.response;
            if (typeof rep === "string") {
                e1.response = response;
            }
            else {
                if (rep.mode === "oneOf" || rep.mode === "anyOf") {
                    rep.type.push(rep);
                }
            }
            e1.description = e1.description || description;
        }
        else {
            e2[0][h] = { response: response, description };
        }
        ep.response[code] = e2;
    };
}
exports.response = response;
function body(data) {
    return function (target, propertyKey, descriptor) {
        const ep = getEndPoint(target, propertyKey, descriptor);
        if (ep.body)
            throw new Error("form object only accept 1 type of body");
        if (ep.method === "get")
            throw new Error("body not applicable for get commands");
        ep.body = data;
    };
}
exports.body = body;
function endPoint(method, url, meta) {
    return function (target, propertyKey, descriptor) {
        var _a;
        target._endpoints = target._endpoints || {};
        if ((_a = target._endpoints[propertyKey + "@" + url]) === null || _a === void 0 ? void 0 : _a[method])
            throw new Error(`end point <${method}> ${url} is already defined`);
        const label = url.split("/").filter(x => x.length);
        if (label.length === 0)
            label.push("default");
        const { description, tag, summary } = meta || {};
        target._endpoints[propertyKey + "@" + url] = target._endpoints[url] || {};
        target._endpoints[propertyKey + "@" + url][method] = {
            deprecated: !!(meta === null || meta === void 0 ? void 0 : meta.deprecated),
            className: target.id(), funcName: propertyKey, protection: typeof (meta === null || meta === void 0 ? void 0 : meta.protection) === "string" ? [meta.protection] : meta === null || meta === void 0 ? void 0 : meta.protection,
            url, method, description: typeof description === "function" ? description(target) : description, response: {}, callback: descriptor.value, operationId: `${target.id()}@${propertyKey}`, summary: typeof summary === "function" ? summary(target) : summary, tag: typeof (meta === null || meta === void 0 ? void 0 : meta.tag) === "function" ? meta.tag(target) : meta === null || meta === void 0 ? void 0 : meta.tag
        };
        descriptor.value["meta"] = [method, url];
    };
}
exports.endPoint = endPoint;
class SwaggerManager {
    constructor() {
        this.allReferenceSchema = {};
        this.endPoint = {};
    }
    addEndPoint(root, ...ep) {
        let prev = true;
        ep.forEach(x => {
            let k2 = root + x.url;
            const PARAM = x.param ? JSON.parse(JSON.stringify(x.param)) : null;
            let CPARAM = (PARAM === null || PARAM === void 0 ? void 0 : PARAM.filter(x => x.required)) || [];
            let NP = (PARAM === null || PARAM === void 0 ? void 0 : PARAM.filter(x => !x.required)) || [];
            let fixed = "";
            const u1 = (PARAM || []).map(x => {
                const req = !!x.required === undefined;
                if (prev === false && req)
                    throw new Error("optional parameter need to be at the back");
                prev = req;
                return `{${x.name}}`;
            });
            let ind = 1;
            while (true) {
                const clone = JSON.parse(JSON.stringify(x));
                let id = k2 + ((u1.length) ? `/${CPARAM.map(x => `{${x.name}}`).join("/")}` : "");
                if (id.endsWith("/"))
                    id = id.substring(0, id.length - 1);
                this.endPoint[id] = this.endPoint[id] || [];
                clone.operationId = clone.operationId + "." + ind++;
                clone.param = CPARAM.map(x => { x.required = true; return x; });
                this.endPoint[id].push(clone);
                const u = NP.pop();
                if (!u)
                    break;
                u && CPARAM.push(u);
            }
        });
    }
    getSwaggerContent(config1, tagLabel) {
        tagLabel = tagLabel || {};
        const info = Object.assign({}, exports.DefaultSwaggerHeader.info, config1 === null || config1 === void 0 ? void 0 : config1.info);
        const config = Object.assign({}, exports.DefaultSwaggerHeader, config1 || {});
        config.info = info;
        const self = this;
        function addSchema(name, model) {
            if (model && self.allReferenceSchema[name] === undefined) {
                self.allReferenceSchema[name] = model;
            }
        }
        const eps = this.endPoint;
        const tags = [];
        const paths = Object.entries(eps).reduce((p, c) => {
            p[c[0]] = c[1].reduce((x, y) => {
                if (y.tag && !tags.find(c => c.name === y.tag)) {
                    tags.push({
                        name: y.tag, description: (tagLabel || {})[y.tag]
                    });
                }
                let bb = y.body;
                const df = y.body ? HasFile(y.body) : false;
                if (y.body) {
                    const sim = isSimpleModel(y.body);
                    bb = df && sim && y.body.subType ? Flatten(y.body, null) : y.body;
                }
                const u = {
                    operationId: y.operationId || (0, crypto_1.randomUUID)(),
                    description: y.description, summary: y.summary, deprecated: y.deprecated,
                };
                if (bb) {
                    const sc = setComponent(bb, false, true, addSchema);
                    u.requestBody = {
                        content: {
                            [df ? "multipart/form-data" : "application/json"]: {
                                schema: sc,
                                example: drawExample(bb)
                            }
                        }
                    };
                }
                u.parameters = [...(y.param || []).map(x => ({
                        name: x.name, in: "path", description: x.description, required: !!x.required, allowEmptyValue: !!x.required, schema: typeof x.type === "string" ? {
                            type: x.type, enum: x.enum
                        } : x.type
                    })), ...(y.query || []).map(x => ({
                        name: x.name, in: "query", description: x.description, required: !!x.required, allowEmptyValue: !!x.required,
                        schema: x.type === "strarray" ? {
                            type: "array", items: typeof x.subType === "string" ? { type: x.subType, enum: x.enum } : x
                        } : (typeof x.type === "string" ? { type: x.type, enum: x.enum } : x.type),
                    })), ...(y.header || []).map(x => ({
                        name: x.name, in: "header", description: x.description, required: !!x.required, enum: x.enum, allowEmptyValue: !!x.required,
                        schema: (typeof x.type === "string" ? { type: x.type } : x.type),
                    }))
                ];
                //#region RESPONSE
                u.responses = Object.entries(y.response).reduce((p, c) => {
                    var _a, _b;
                    const ret = {
                        description: (_a = c[1]) === null || _a === void 0 ? void 0 : _a[1],
                        content: Object.entries(((_b = c[1]) === null || _b === void 0 ? void 0 : _b[0]) || {}).reduce((p, c) => {
                            const y = c[1];
                            p[c[0]] = {
                                description: c[1].description
                            };
                            if (typeof c[1].response === "string") {
                                p[c[0]] = Object.assign(p[c[0]], {
                                    example: c[1].response
                                });
                            }
                            else {
                                const mde = c[1].response;
                                if (isComplexModel(mde)) {
                                    p[c[0]].schema = setComponent(mde, false, false, addSchema);
                                    p[c[0]].example = drawExample(mde);
                                    return p;
                                }
                                else {
                                    const u = mde;
                                    if (u.type !== "array" && u.type !== "object") {
                                        if (u.type === "strarray") {
                                            p[c[0]] = Object.assign(p[c[0]], {
                                                schema: { type: "array", items: u.subType },
                                                example: u.example
                                            });
                                        }
                                        else {
                                            p[c[0]].schema = { type: u.type };
                                        }
                                    }
                                    else {
                                        const y = u.type === "array" ? {
                                            type: "array",
                                            items: setComponent(u, false, false, addSchema),
                                            example: drawExample(mde)
                                        } : setComponent(u, false, false, addSchema);
                                        p[c[0]] = Object.assign(p[c[0]], { schema: y, example: drawExample(mde) });
                                    }
                                    return p;
                                }
                            }
                            return p;
                        }, {})
                    };
                    p[c[0]] = ret;
                    return p;
                }, {});
                u.responses["500"] = u.responses["500"] || {
                    $ref: `#/components/responses/UnknownError`
                };
                u.responses["200"] = u.responses["200"] || {
                    description: "Function executed successfully",
                };
                u.responses["401"] = u.responses["401"] || {
                    description: "unauthorized",
                    content: {
                        "text/plain": {
                            example: "unauthorized"
                        }
                    }
                };
                u.responses["404"] = u.responses["404"] || {
                    description: "page not found",
                    content: {
                        "text/plain": {
                            example: "page not found"
                        }
                    }
                };
                if (y.tag) {
                    u.tags = [y.tag];
                    delete tagLabel[y.tag];
                }
                //#endregion
                x[y.method] = u;
                return x;
            }, p[c[0]] || {});
            return p;
        }, {});
        tags.push(...Object.entries(tagLabel).map(c => ({ name: c[0], description: "" })));
        const t = Object.assign({}, config, { tags: tags }, { paths: paths,
            components: {
                responses: {},
                schemas: Object.entries(this.allReferenceSchema).reduce((s, ch) => {
                    s[ch[0]] = setComponent(ch[1], true, HasFile(ch[1]));
                    return s;
                }, {})
            }
        });
        const yy = t.components.responses || {};
        yy["UnknownError"] = {
            description: "Application error",
            content: {
                "application/json": {
                    schema: {
                        type: "object",
                        properties: {
                            code: { type: "integer" },
                            message: { type: "string" }
                        }
                    }, example: {
                        code: 500, message: "application error"
                    }
                }
            }
        };
        t.components.responses = yy;
        return t;
    }
}
exports.SwaggerManager = SwaggerManager;
exports.DefaultSwaggerHeader = {
    openapi: "3.0.1",
    info: {
        version: "1", title: "test", contact: { name: "sinwah" },
        license: { name: "license", url: "/" }
    },
    servers: undefined,
    host: "localhost",
    basePath: "/",
    schemas: ["http"],
    consumes: [],
    produces: []
};
