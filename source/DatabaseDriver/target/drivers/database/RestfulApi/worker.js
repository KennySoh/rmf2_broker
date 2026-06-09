"use strict";
//WORKER_THREAD
Object.defineProperty(exports, "__esModule", { value: true });
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const worker_threads_1 = require("worker_threads");
const utility_1 = require("./utility");
const log4js_1 = require("log4js");
const root_1 = require("../../../root");
(0, root_1.init)(worker_threads_1.workerData.root);
(0, sharedlibrary_1.initiate)("REST_API_WORKER", undefined, undefined, process.env.RMF_LOGGER_HOST).finally(() => {
    var _a;
    const { Config, criteria, Column, Auth } = worker_threads_1.workerData;
    function getArray(d) {
        return d.map(x => x === null || (0, sharedlibrary_1.isElement)(x) ? { value: x } : Array.isArray(x) ? { value: x } : x);
    }
    let dataCallback = (data) => Array.isArray(data) ? getArray(data) : [data];
    function get(value) {
        return value === null || (0, sharedlibrary_1.isElement)(value) ? { value } : value;
    }
    function GetURL(url, data) {
        const m = url.indexOf("/", 1);
        if (m < 0)
            return data;
        const key = url.substring(1, m);
        if (Array.isArray(data)) {
            const val = parseInt(key);
            return get(data[val]);
        }
        if (data[key] === undefined)
            return {};
        return GetURL(url.substring(m), get(data[key]));
    }
    if ((_a = Config.callback) === null || _a === void 0 ? void 0 : _a.startsWith("/")) {
        dataCallback = (data) => {
            const y = GetURL(Config.callback || "", data);
            return Array.isArray(y) ? getArray(y) : [y];
        };
    }
    (0, utility_1.getHeader)(Config, Auth).then(token => {
        const header = [];
        if (!Config.auth.authUrl) {
            if (Config.auth.userId.length && Config.auth.password.length) {
                header.push(["Authorization", "Basic " + Buffer.from(Config.auth.userId + ":" + Config.auth.password).toString("base64")]);
            }
        }
        else {
            header.push(["Authorization", "Bearer " + token.key]);
        }
        fetch(Config.host, {
            method: Config.method || "get",
            headers: header.concat(...Object.entries(Config.headers || {})),
            body: Config.body
        }).then(data => {
            data.json().then(d => {
                var _a;
                const i = dataCallback(d);
                let resp = Array.isArray(i) ? i : [i];
                if (criteria === null || criteria === void 0 ? void 0 : criteria.criteria) {
                    const cr = criteria.criteria;
                    resp = resp.filter(x => Array.isArray(x) ? false : (0, sharedlibrary_1.get_filter)(cr, x === null || (0, sharedlibrary_1.isElement)(x) ? { value: x } : x));
                }
                if (Column) {
                    resp = resp.map(x => {
                        return Column.reduce((p, c) => {
                            switch (c.type) {
                                case "boolean":
                                    p[c.name] = !!x[c.name];
                                    break;
                                case "integer": {
                                    const y = x[c.name];
                                    p[c.name] = y === null || y === undefined ? y : (typeof y === "number" ? y : parseInt(`${y}`));
                                    break;
                                }
                                case "number": {
                                    const y = x[c.name];
                                    p[c.name] = y === null || y === undefined ? y : (typeof y === "number" ? y : parseFloat(`${y}`));
                                    break;
                                }
                                case "string":
                                    {
                                        const y = x[c.name];
                                        p[c.name] = y === null || y === undefined ? y : (typeof y === "number" ? y : (`${y}`));
                                    }
                                    break;
                                case "array":
                                    {
                                        const y = x[c.name];
                                        p[c.name] = Array.isArray(y) ? y : null;
                                    }
                                    break;
                                case "object": {
                                    p[c.name] = x[c.name];
                                }
                            }
                            return p;
                        }, {});
                    });
                }
                if ((_a = criteria === null || criteria === void 0 ? void 0 : criteria.order) === null || _a === void 0 ? void 0 : _a.field) {
                    const cr = criteria.order;
                    const asc = cr.ascending ? 1 : -1;
                    const f = cr.field;
                    resp = resp.sort((a, b) => {
                        if (a === null || b === null || (0, sharedlibrary_1.isElement)(a) || (0, sharedlibrary_1.isElement)(b) || Array.isArray(a) || Array.isArray(b))
                            return 0;
                        const x = a[f], y = b[f];
                        if ((x === null || x === undefined) && (y === null || y === undefined))
                            return 0;
                        if (x === null || x === undefined)
                            return 1;
                        if (y === null || y === undefined)
                            return -1;
                        if ((0, sharedlibrary_1.isElement)(x) && (0, sharedlibrary_1.isElement)(y)) {
                            return x > y ? asc : -asc;
                        }
                        return 0;
                    });
                }
                const count = resp.length;
                if (criteria === null || criteria === void 0 ? void 0 : criteria.pagination) {
                    const cr = criteria.pagination;
                    const sz = cr.page_size;
                    const offset = sz * cr.current_page;
                    const last = offset + sz;
                    resp = resp.slice(offset, last);
                }
                const column = Object.entries(d[0] || {}).map(c => {
                    let tt = typeof c[1];
                    switch (tt) {
                        case "bigint":
                        case "number": return { name: c[0], type: "number" };
                        case "boolean": return { name: c[0], type: "boolean" };
                        case "function":
                        case "object": return { name: c[0], type: Array.isArray(c[1]) ? "array" : "object" };
                        case "string":
                        case "symbol": return { name: c[0], type: "string" };
                        case "undefined": return { name: c[0], type: "string" };
                    }
                });
                worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ data: resp, count, column, error: undefined });
                (0, log4js_1.shutdown)(() => { });
            }).catch(ex => {
                worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ error: ex.toString() });
                (0, log4js_1.shutdown)(() => { });
            });
        }).catch(ex => {
            worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ error: ex.toString() });
            (0, log4js_1.shutdown)(() => { });
        });
    });
});
