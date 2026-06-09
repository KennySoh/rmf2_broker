"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseServer = exports.TABLE = exports.SCHEMA = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DataConnection_1 = require("./DataConnection");
const unzipper_1 = __importDefault(require("unzipper"));
const fs_1 = __importDefault(require("fs"));
const stream_1 = require("stream");
const path_1 = __importDefault(require("path"));
const drivers_1 = require("@rmf/drivers");
const drivers_2 = require("@rmf/drivers");
exports.SCHEMA = "master", exports.TABLE = "table01";
class DatabaseServer extends drivers_1.DbDriver {
    getSchema(connection, schema, table) {
        return new Promise((res, rej) => {
            const c = drivers_2.DbConnection.connections[connection];
            if (!c)
                return rej("connection not found");
            c.raw_search('select * from "' + table + '"', new drivers_2.NumberSequence()).then(d => {
                res({
                    connection, schema: exports.SCHEMA, table: exports.TABLE, column: ((d === null || d === void 0 ? void 0 : d.column) || []).map(x => new sharedlibrary_1.ColumnString(x.name, "multiline")), readonly: true
                });
            });
        });
    }
    getName(s) {
        return { schema: exports.SCHEMA, table: exports.TABLE };
    }
    createSql(table) {
        return "";
    }
    _config() {
        return [
            new sharedlibrary_1.ColumnFile("file", { required: true }),
            new sharedlibrary_1.ColumnBoolean("header"),
            new sharedlibrary_1.ColumnString("delimiter"),
            new sharedlibrary_1.ColumnComplex("config", [], undefined, { description: "column type json, {column_name: integer|number|date|string}", meta: null, required: true })
        ];
    }
    constructor() {
        super(() => new drivers_2.NumberSequence("P", 1), (s) => `[${s}]`, (s, t) => `[${s}].[${t}]`);
        DatabaseServer.instance = this;
        this.initiate = (name, config, buffers) => {
            const file = Object.values(buffers)[0];
            if (!file)
                return Promise.resolve();
            return new Promise(res => {
                fs_1.default.mkdir("./data/" + name, { recursive: true }, () => {
                    const x = stream_1.Readable.from(file);
                    x.pipe(unzipper_1.default.Parse()).on("entry", (entry) => {
                        const fileName = "./data/" + name + "/" + path_1.default.basename(entry.path);
                        if (/\/$/.test(entry.path)) {
                            return;
                        }
                        entry.pipe(fs_1.default.createWriteStream(fileName));
                    }).on("end", () => res());
                });
            });
        };
    }
    name() { return "FileGroupReaders"; }
    parseSql(sql) {
        return [];
    }
    create(name, config) {
        return new Promise((res, rej) => {
            const d = new DataConnection_1.DatabaseConnection(name, this, config);
            res(d);
        });
    }
}
exports.DatabaseServer = DatabaseServer;
