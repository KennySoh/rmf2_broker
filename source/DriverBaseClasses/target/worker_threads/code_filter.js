"use strict";
//WORKER_THREAD
var _a;
Object.defineProperty(exports, "__esModule", { value: true });
require("@rmf/databasedriver");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const worker_threads_1 = require("worker_threads");
const root_1 = require("../root");
let data = worker_threads_1.workerData.data;
const cr = worker_threads_1.workerData.criteria;
(0, root_1.init)(worker_threads_1.workerData.root);
if (cr.criteria) {
    const c = cr.criteria;
    data = data.filter(d => (0, sharedlibrary_1.get_filter)(c, d));
}
if ((_a = cr.order) === null || _a === void 0 ? void 0 : _a.field) {
    const asc = cr.order.ascending ? 1 : -1;
    const f = cr.order.field;
    data = data.sort((a, b) => {
        const x = a[f], y = b[f];
        if (x === null)
            return 1;
        if (y === null)
            return -1;
        return x > y ? asc : -asc;
    });
}
const count = data.length;
if (cr.pagination) {
    const sz = cr.pagination.page_size;
    const offset = sz * cr.pagination.current_page;
    const last = offset + sz;
    data = data.slice(offset, last);
}
const s = {
    data, count
};
worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ data, count });
