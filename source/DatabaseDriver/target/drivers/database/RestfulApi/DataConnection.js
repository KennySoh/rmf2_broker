"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseConnection = void 0;
const worker_threads_1 = require("worker_threads");
const utility_1 = require("./utility");
const root_1 = require("../../../root");
const path_1 = __importDefault(require("path"));
const drivers_1 = require("@rmf/drivers");
class DatabaseConnection extends drivers_1.DbConnection {
    dispose() {
        return Promise.resolve();
    }
    get type() {
        return "RestAPI";
    }
    constructor(name, driver, config, noRegister) {
        super(name, driver, config, noRegister);
        this.column = [];
        this.auth = null;
        this._config = config;
    }
    initiate() {
        const config = this._config;
        return new Promise(res1 => {
            (0, utility_1.getHeader)(config, this.auth || undefined).then(o => {
                if (o === null)
                    return res1(null);
                this.auth = o;
            });
        });
    }
    read(entity, criteria) {
        const cfg = {
            Config: this._config, Auth: this.auth || undefined, criteria: criteria, Column: this.column, root: (0, root_1.getRoot)(__dirname, null)
        };
        return new Promise((res, rej) => {
            const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, "../../.."), "drivers/database/RestfulApi/worker.js"), {
                workerData: cfg,
                env: process.env
            });
            worker.on("message", (data) => {
                worker.terminate().finally(() => {
                    //data: resp, count, column , error:undefined
                    res({ data: data.data, count: data.count });
                });
            });
            worker.on("error", (err) => {
                worker.terminate().finally(() => {
                    rej(err);
                });
            });
        });
    }
    raw_search(statement, seq) {
        const temp = (0, drivers_1.parseStatement)(statement);
        return new Promise((r, rej) => {
            const cfg = {
                Config: this._config, Auth: this.auth || undefined, criteria: temp[1], Column: this.column, root: (0, root_1.getRoot)(__dirname, null)
            };
            const worker = new worker_threads_1.Worker((0, root_1.getRoot)(path_1.default.resolve(__dirname, "../../.."), "drivers/database/RestfulApi/worker.js"), {
                workerData: cfg, env: process.env
            });
            worker.on("message", (data) => {
                worker.terminate().finally(() => {
                    r({ data: data.data, column: data.column });
                });
            });
            worker.on("error", (err) => {
                worker.terminate().finally(() => {
                    rej(err);
                });
            });
        });
    }
    insert(entity, ...data1) {
        return Promise.reject("Not implemented");
    }
    updateByCriteria(entity, data, criteria) {
        return Promise.reject("not implemented");
    }
    removeByCriteria(entity, criteria) {
        return Promise.reject("not implementerd");
    }
    transact() {
        return Promise.reject("not implementerd");
    }
    commit(trans) {
        return Promise.reject("not implementerd");
    }
    rollback(trans) {
        return Promise.reject("not implementerd");
    }
    _connect() {
        return new Promise(Res => {
            this.initiate().then(x => {
                return Res(x !== null);
            });
        });
    }
    _close() {
        return Promise.resolve();
    }
    clone() {
        return new DatabaseConnection(this.name, this.driver, this._config, true);
    }
}
exports.DatabaseConnection = DatabaseConnection;
