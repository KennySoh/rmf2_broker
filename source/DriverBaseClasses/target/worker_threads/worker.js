"use strict";
//WORKER_THREAD
Object.defineProperty(exports, "__esModule", { value: true });
require("@rmf/databasedriver");
const worker_threads_1 = require("worker_threads");
const root_1 = require("../root");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
function isNumeric(n) {
    const x = parseFloat(n);
    return !isNaN(x) && isFinite(x);
}
;
const project = worker_threads_1.workerData.project;
const newColumn = (worker_threads_1.workerData.newColumn || []).reduce((p, x) => {
    const xx = x.indexOf("=");
    const _cmd = x.substring(xx + 1);
    if (_cmd.startsWith("@")) {
        try {
            p[x.substring(0, xx)] = new Function("data", "return " + _cmd.substring(1));
        }
        catch (ex) {
        }
    }
    else {
        const yy = _cmd.split("+").map(k => {
            const b = k.trim();
            if (b.startsWith("[") && b.endsWith("]"))
                return "data[\"" + b.substring(1, b.length - 1) + "\"]";
            if (b.length > 2 && b.startsWith('"') && b.endsWith('"'))
                return `"${b.substring(1, b.length - 1)}"`;
            if (isNumeric(b))
                return b;
            return `"${b}"`;
        }).join(" + ");
        p[x.substring(0, xx)] = new Function("data", "return " + yy);
    }
    return p;
}, {});
(0, root_1.init)(worker_threads_1.workerData.root);
(0, sharedlibrary_1.initiate)("DB_UTIL_WORKER", undefined, undefined, process.env.RMF_LOGGER_HOST).then(sh => {
    const logger = (0, sharedlibrary_1.getLog)();
    const m = worker_threads_1.workerData.match || {};
    const emp = Object.keys(newColumn).length;
    const data1 = (worker_threads_1.workerData.data || []).map((data, i) => {
        var t = data;
        if (project === null || project === void 0 ? void 0 : project.length) {
            t = project.reduce((p, c) => {
                if (data[m[c]] !== undefined)
                    p[c] = data[m[c]];
                return p;
            }, {});
        }
        else {
            const em = Object.entries(m);
            t = emp ? {} : em.length ? em.reduce((p, c) => {
                p[c[0]] = t[c[1]];
                return p;
            }, {}) : t;
        }
        return Object.entries(newColumn).reduce((tq, x) => {
            try {
                const yy = x[1](t);
                tq[x[0]] = yy === undefined ? x[1](data) : yy;
            }
            catch (ex) {
                logger.error(ex);
            }
            return tq;
        }, t);
    });
    worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage(data1);
    sh();
});
