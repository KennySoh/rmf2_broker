"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || function (mod) {
    if (mod && mod.__esModule) return mod;
    var result = {};
    if (mod != null) for (var k in mod) if (k !== "default" && Object.prototype.hasOwnProperty.call(mod, k)) __createBinding(result, mod, k);
    __setModuleDefault(result, mod);
    return result;
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.WebController = void 0;
const multer = __importStar(require("multer"));
const Express = __importStar(require("express"));
const body_parser_1 = __importDefault(require("body-parser"));
const swaggerUtil_1 = require("./swaggerUtil");
const crypto_1 = require("crypto");
const swagger_ui_express_1 = __importDefault(require("swagger-ui-express"));
const types_1 = require("util/types");
const _1 = require(".");
var jsonParser = body_parser_1.default.json();
const upload = multer.default();
const logger = (0, _1.getLog)();
function _parseInt(s) {
    if (!s)
        return null;
    const u = parseInt(s);
    return isNaN(u) ? null : u;
}
function _parseFloat(s) {
    if (!s)
        return null;
    const u = parseFloat(s);
    return isNaN(u) ? null : u;
}
function getParam(param, val) {
    return param.reduce((p, c) => {
        let v = val[c.name];
        if (v === undefined)
            return p;
        p = p || {};
        if (c.type === "strarray" || Array.isArray(v)) {
            v = Array.isArray(v) ? v : [v];
            if (v.length === 0) {
                p[c.name] = null;
                return p;
            }
            const y = c.type === "strarray" ? c.subType : c.type;
            const tt = typeof y === "string" ? y : y.type;
            switch (c.type === "strarray" ? c.type : tt) {
                case "strarray":
                    p[c.name] = v.map(v => {
                        switch (c.subType) {
                            case "boolean": return v === "1" || v === "true";
                            case "integer": return _parseInt(v);
                            case "number": return _parseFloat(v);
                            default: return v ? `${v}` : "";
                        }
                    });
                    return p;
                case "boolean":
                    p[c.name] = v.map(v => v === "1" || v === "true");
                    return p;
                case "integer":
                    p[c.name] = v.map(v => _parseInt(v));
                    return p;
                case "number":
                    p[c.name] = v.map(v => _parseFloat(v));
                    return p;
                default: p[c.name] = v;
            }
            return p;
        }
        if (v === undefined) {
            p[c.name] = null;
            return p;
        }
        const tt = typeof c.type === "string" ? c.type : c.type.type;
        switch (tt) {
            case "boolean":
                p[c.name] = v === "1" || v === "true";
                return p;
            case "integer":
                p[c.name] = _parseInt(v);
                return p;
            case "number":
                p[c.name] = _parseFloat(v);
                return p;
            default: p[c.name] = v;
        }
        return p;
    }, undefined);
}
function processd(data, parent, model, _file) {
    return Object.entries(model.subType || {}).reduce((x, y) => {
        const u = y[1];
        if ((0, swaggerUtil_1.isComplexModel)(u))
            return x;
        if ((0, swaggerUtil_1.isSimpleModel)(u)) {
            x[y[0]] = processd(data, `${parent}.${y[0]}`, u, _file);
            return x;
        }
        const ky = `${parent}.${y[0]}`;
        if (y[1].type === "file") {
            const file = _file[ky];
            x[y[0]] = file ? {
                filename: file.filename, originalname: file.originalname, size: file.size, mime: file.mimetype, data: file.buffer
            } : null;
        }
        else {
            x[y[0]] = data[ky];
        }
        return x;
    }, {});
}
class WebController {
    get endpoints() { return this._endpoints || {}; }
    get endPointList() {
        return Object.values(this.endpoints).reduce((p, c) => {
            return Object.values(c).reduce((x, y) => { if (y)
                p.push(y); return p; }, p);
        }, []);
    }
    create(root, route) {
        const method = route[0], rurl = root;
        const ep = route[1];
        const hasFile = ep.body && (0, swaggerUtil_1.HasFile)(ep.body);
        const arr = WebController.allEndPoint[this.baseUrl || "/"] || [];
        arr.push(ep);
        WebController.allEndPoint[this.baseUrl || "/"] = arr;
        const url = ep.url + "/" + (ep.param || []).map(x => `:${x.name}${x.required ? "" : "?"}`).join("/");
        const cb = (request, response, next) => {
            const h = request.headers || {};
            const param = getParam(ep.param || [], request.params);
            const query = getParam(ep.query || [], request.query) || {};
            const header = getParam(ep.header || [], h);
            const cookie = getParam(ep.cookie || [], request.cookies);
            const ay = (ep.protection ? ep.protection.reduce((p, c) => {
                return new Promise((Res, Rej) => {
                    p.then(ok => {
                        const pp = this.protection[c];
                        if (!pp || ok)
                            return Res(ok);
                        ;
                        pp.protect(request, response, next).then(x => {
                            Res(x);
                        }).catch(ex => {
                            Rej(c);
                        });
                    }).catch(Rej);
                });
            }, Promise.resolve(null)) : Promise.resolve(null));
            const self = this;
            const resp = response;
            ay.then((user) => {
                let m = request.body;
                if (ep.body && hasFile && (0, swaggerUtil_1.isSimpleModel)(ep.body)) {
                    const ffs = (Array.isArray(request.files) ? request.files : []).reduce((p, c) => {
                        p[c.fieldname] = c;
                        return p;
                    }, {});
                    const y = ep.body;
                    m = y.type === "object" ? Object.entries(y.subType || {}).reduce((p, c) => {
                        if ((0, swaggerUtil_1.isComplexModel)(c[1]))
                            return p;
                        if ((0, swaggerUtil_1.isSimpleModel)(c[1])) {
                            p[c[0]] = processd(request.body, c[0], c[1], ffs);
                            return p;
                        }
                        if (c[1].type === "file") {
                            //filename:string,size:integer,mime:string,data:Buffer
                            const ff = ffs[c[0]];
                            p[c[0]] = ff ? {
                                filename: ff.filename || ff.originalname, originalname: ff.originalname, size: ff.size, mime: ff.mimetype, data: ff.buffer
                            } : null;
                        }
                        else {
                            p[c[0]] = request.body[c[0]];
                        }
                        return p;
                    }, {}) : request.body;
                }
                const opt = { header, query, param, body: m, cookie, user };
                if (ep.callback) {
                    try {
                        const u = (ep.callback.apply(self, [opt]));
                        if ((0, types_1.isPromise)(u)) {
                            u.then(reply => {
                                resp.send(reply);
                            }).catch(ex => {
                                if (ex.code && ex.message) {
                                    logger.error(ex);
                                    return resp.status(ex.code).send(ex.message);
                                }
                                resp.status(500).send({ code: 500, message: `${ex}` });
                            });
                        }
                        else {
                            resp.send(u);
                        }
                    }
                    catch (ex) {
                        if (ex.code && ex.message) {
                            logger.error(ex);
                            return resp.status(ex.code).send(ex.message);
                        }
                        resp.status(500).send({ code: 500, message: `${ex}` });
                    }
                }
                else {
                    response.status(503).send({ code: 503, message: "no callback defined" });
                }
            }).catch(ex => {
                return response.status(403).send({ code: 403, message: `Unauthorized by ${ex}` });
            });
        };
        if (hasFile) {
            this.rou[method](url, upload.any(), cb.bind(this));
        }
        else {
            this.rou[method](url, upload.any(), cb.bind(this));
        }
    }
    constructor(app, baseUrl, protect) {
        this.protection = {};
        this.protection = protect || {};
        baseUrl = baseUrl || "";
        this.baseUrl = baseUrl;
        app.use(jsonParser);
        this.rou = Express.Router();
        Object.entries(this.endpoints).forEach(routes => {
            Object.entries(routes[1]).forEach(route => {
                this.create(routes[0], route);
            });
        });
        app.use(baseUrl ? `${baseUrl}` : "/", this.rou);
    }
    addRoute(url, method, callback, meta) {
        var _a;
        const routeId = (meta === null || meta === void 0 ? void 0 : meta.operationId) || `${(meta === null || meta === void 0 ? void 0 : meta.label) || (0, crypto_1.randomUUID)()}@${url}`;
        const y = this.endpoints[routeId] || {};
        const m = url.split("/");
        const EP = {
            operationId: routeId, url, method, className: this.id(), callback, tag: meta === null || meta === void 0 ? void 0 : meta.tag, funcName: m[m.length - 1], response: {}, deprecated: !!(meta === null || meta === void 0 ? void 0 : meta.deprecated),
        };
        (_a = meta === null || meta === void 0 ? void 0 : meta.query) === null || _a === void 0 ? void 0 : _a.forEach(x => {
            if (typeof x.type === "string")
                return;
        });
        y[method] = Object.assign(EP, meta || {});
        this.endpoints[routeId] = y;
        const sy = WebController.allEndPoint[this.baseUrl || "/"] || [];
        sy.push(EP);
        WebController.allEndPoint[this.baseUrl || "/"] = sy;
        this.create(url, [method, EP]);
    }
    static serveSwagger(manager, app, url, config, tag) {
        const swagger = manager.getSwaggerContent(config, tag || {});
        app.get("/swagger.json", (req, resp) => {
            resp.send(swagger);
        });
        app.use(url.startsWith("/") ? url : `/${url}`, swagger_ui_express_1.default.serve, (a, b, c) => {
            c();
        }, swagger_ui_express_1.default.setup(swagger));
        return swagger;
    }
    static getTypeScriptArgu() {
        function getName(s) {
            if (s.indexOf(" ") >= 0 || s.indexOf("\t") >= 0)
                return `"${s}"`;
            return s;
        }
        function getStr(mode) {
            var _a;
            if ((0, swaggerUtil_1.isComplexModel)(mode)) {
                return mode.type.map(x => getStr(x)).join("|");
            }
            if ((0, swaggerUtil_1.isSimpleModel)(mode)) {
                const y = mode;
                const u = "{" + Object.entries(y.subType || {}).reduce((p, c) => {
                    p.push(`${getName(c[0])}${c[1].required ? "" : "?"}:${getStr(c[1])}`);
                    return p;
                }, []).join(", ") + "}";
                return y.type === "array" ? `${u}[]` : u;
            }
            const mt = typeof mode.type === "string" ? mode.type : mode.type.type;
            const en = ((_a = mode.enum) === null || _a === void 0 ? void 0 : _a.length) ? "(" + mode.enum.map(x => typeof x === "number" ? `${x}` : `"${x}"`).join("|") + ")" : mt;
            switch (mode.type) {
                case "file": return `{filename:string,size:integer,mime:string,data:Buffer}`;
                case "strarray": {
                    const t2 = mt === "file" ? "string" : en;
                    return `${t2}${mt === "file" ? "/*file*/" : ""}[]`;
                }
                default: return `${en}`;
            }
        }
        Object.values(this.allEndPoint).forEach(x => {
            x.forEach(ep => {
                var _a, _b, _c, _d;
                const header = ((_a = ep.header) === null || _a === void 0 ? void 0 : _a.length) ? "header:{ " + (ep.header || []).reduce((p, c) => {
                    p.push(`${getName(c.name)}${c.required ? "" : "?"}:${getStr(c)}`);
                    return p;
                }, []).join(", ") + " }" : "";
                const params = ((_b = ep.param) === null || _b === void 0 ? void 0 : _b.length) ? "param:{ " + (ep.param || []).reduce((p, c) => {
                    p.push(`${getName(c.name)}${c.required ? "" : "?"}:${getStr(c)}`);
                    return p;
                }, []).join(", ") + " }" : "";
                const cookie = ((_c = ep.cookie) === null || _c === void 0 ? void 0 : _c.length) ? "cookie:{ " + (ep.cookie || []).reduce((p, c) => {
                    p.push(`${getName(c.name)}${c.required ? "" : "?"}:${getStr(c)}`);
                    return p;
                }, []).join(", ") + " }" : "";
                const query = ((_d = ep.query) === null || _d === void 0 ? void 0 : _d.length) ? "query:{ " + (ep.query || []).reduce((p, c) => {
                    p.push(`${getName(c.name)}${c.required ? "" : "?"}:${getStr(c)}`);
                    return p;
                }, []).join(", ") + " }" : "";
                const body = ep.body ? "body:" + getStr(ep.body) : "";
                const o = Object.entries(ep.response).filter(x => parseInt(x[0]) < 300).map((x) => {
                    return getStr(x[1][0].response);
                }).join("|");
                const x = [header, params, query, body, cookie].filter(x => x.length).join(", ");
            });
        });
    }
}
exports.WebController = WebController;
WebController.allEndPoint = {};
WebController.allSchemas = {};
