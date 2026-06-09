"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const worker_threads_1 = require("worker_threads");
const dns_1 = require("dns");
(0, dns_1.resolve)(worker_threads_1.workerData, (err, d) => {
    worker_threads_1.parentPort === null || worker_threads_1.parentPort === void 0 ? void 0 : worker_threads_1.parentPort.postMessage((d === null || d === void 0 ? void 0 : d[0]) || "");
});
// send the hashedArray to the parent thread
