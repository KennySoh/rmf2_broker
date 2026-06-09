"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.QueryData = QueryData;
const worker_threads_1 = require("worker_threads");
const path_1 = __importDefault(require("path"));
const drivers_1 = require("@rmf/drivers");
const root_1 = require("../root");
/**
 *
 * @param param const  conn : KeyValuePair<{driver:string,conn: DatabaseConfig}>= workerData.connection
 * const queryStmt : QueryParameter = workerData.query;

 */
function QueryData(param) {
    return new Promise((res, rej) => {
        const conn = Object.entries(drivers_1.DbConnection.connections).reduce((p, c) => {
            p[c[0]] = {
                driver: c[1].driver.name(), conn: c[1].Config
            };
            return p;
        }, {});
        const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, ".."), "query/process.js"), {
            workerData: { query: param, conn, root: (0, root_1.getRoot)(__dirname, null) },
            env: process.env
        });
        worker.on("message", (data) => {
            worker.terminate().finally(() => {
                Array.isArray(data) ? res(data) : rej(data);
            });
        });
        worker.on("error", (err) => {
            worker.terminate().finally(() => {
                rej({ error: err.message });
            });
        });
    });
} ///home/node/app/DatabaseDriver/target/query/process.js
