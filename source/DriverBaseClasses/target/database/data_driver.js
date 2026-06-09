"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DbDriver = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
class DbDriver {
    constructor(seq, callback, table) {
        this.initiate = null;
        if (DbDriver.drivers[this.name()])
            throw new Error("Database drivers already registered <" + this.name());
        DbDriver.drivers[this.name()] = this;
        this.sequence = seq;
        this.callback = callback;
        this.table = table;
    }
    config() {
        return [new sharedlibrary_1.ColumnString("host", "string", 512, undefined, { required: true }), ...this._config()];
    }
    connect(config) {
        const conn = this.create("", config);
        return new Promise((res, rej) => {
            conn.then(x => {
                x.connect().then(x => {
                    x ? res(x) : rej(new Error("unable to connect"));
                }).catch(rej);
            }).catch(rej);
        });
    }
}
exports.DbDriver = DbDriver;
DbDriver.drivers = {};
