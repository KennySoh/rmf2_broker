"use strict";
//WORKER_THREAD
Object.defineProperty(exports, "__esModule", { value: true });
require("@rmf/databasedriver");
const worker_threads_1 = require("worker_threads");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const root_1 = require("../root");
const drivers_1 = require("@rmf/drivers");
const queryfn_1 = require("./queryfn");
function w(a) {
    if (typeof a === "object")
        return JSON.stringify(a);
    if (typeof a === "symbol")
        return "<<symbol>>";
    if (typeof a === "function")
        return "<<function>>";
    return `${a}`;
}
const conn = worker_threads_1.workerData.conn;
const queryStmt = worker_threads_1.workerData.query;
(0, root_1.init)(worker_threads_1.workerData.root);
(0, sharedlibrary_1.initiate)("query_process").then((shut) => {
    const logger = (0, sharedlibrary_1.getLog)();
    const cc = Object.entries(conn);
    if (cc.length) {
        Promise.all(cc.map(data => {
            return new Promise(res => {
                const dri = drivers_1.DbDriver.drivers[data[1].driver];
                if (!dri) {
                    worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ error: "error" });
                    return shut();
                }
                dri.create(data[0], data[1].conn).then((tc) => {
                    res();
                }).catch(() => {
                    res();
                });
            });
        })).finally(() => {
            logger.info("QUERYING DATA");
            (0, queryfn_1._QueryData)(queryStmt).then(data => {
                worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage(data);
                shut();
            }).catch((e) => {
                worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ error: "unable to query", detail: e });
                shut();
            });
        });
    }
    else {
        worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage({ error: "unable to query", detail: "no coonnection" });
        shut();
    }
});
