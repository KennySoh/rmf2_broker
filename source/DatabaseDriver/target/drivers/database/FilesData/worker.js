"use strict";
//WORKER_THREAD
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const worker_threads_1 = require("worker_threads");
const fs_1 = __importDefault(require("fs"));
const root_1 = require("../../../root");
(0, root_1.init)(worker_threads_1.workerData.root);
const { header, delimiter } = worker_threads_1.workerData.config;
const col = worker_threads_1.workerData.col;
(0, sharedlibrary_1.initiate)("FileData-Worker", undefined, undefined, process.env.RMF_LOGGER_HOST).then(log => {
    fs_1.default.readFile("./data/" + worker_threads_1.workerData.name + "/" + worker_threads_1.workerData.table, { encoding: "utf-8" }, (Err, data) => {
        var _a;
        const d = (data || "").split("\n").map(e => e.trim()).slice(header ? 1 : 0).filter(x => x.length);
        let o = d.reduce((p, c) => {
            const row = c.split(delimiter);
            const cur = col.reduce((x, y, i) => {
                if (row[i] === "null") {
                    x[y.name] = null;
                }
                else {
                    switch (y.type) {
                        case "date":
                            x[y.name] = new Date(row[i]);
                            break;
                        case "integer":
                            x[y.name] = parseInt(row[i]);
                            break;
                        case "number":
                            x[y.name] = parseFloat(row[i]);
                            break;
                        default: x[y.name] = row[i];
                    }
                }
                return x;
            }, {});
            if (worker_threads_1.workerData.stmt[1].criteria) {
                const t = ((0, sharedlibrary_1.get_filter)(worker_threads_1.workerData.stmt[1].criteria, cur));
                if (t) {
                    p.push(cur);
                }
            }
            else {
                p.push(cur);
            }
            return p;
        }, []);
        const cr = worker_threads_1.workerData.stmt[1];
        if ((_a = cr.order) === null || _a === void 0 ? void 0 : _a.field) {
            const asc = cr.order.ascending ? 1 : -1;
            const f = cr.order.field;
            o = o.sort((a, b) => {
                const x = a[f], y = b[f];
                if (x === null)
                    return 1;
                if (y === null)
                    return -1;
                return x > y ? asc : -asc;
            });
        }
        const cnt = o.length;
        if (cr.pagination) {
            const sz = cr.pagination.page_size;
            const offset = sz * cr.pagination.current_page;
            const last = offset + sz;
            o = o.slice(offset, last);
        }
        worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ data: o, count: cnt, column: col });
        log();
    });
});
