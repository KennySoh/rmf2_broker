"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseServer = exports.TABLE = exports.SCHEMA = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DataConnection_1 = require("./DataConnection");
const drivers_1 = require("@rmf/drivers");
exports.SCHEMA = "master", exports.TABLE = "table01";
class DatabaseServer extends drivers_1.DbDriver {
    getSchema(connection, schema, table) {
        return new Promise((res, rej) => {
            const c = drivers_1.DbConnection.connections[connection];
            if (!c)
                return rej("connection not found");
            c.raw_search("select * from table", new drivers_1.NumberSequence()).then(d => {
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
            new sharedlibrary_1.ColumnComplex("config", [], undefined, { description: "column type json, {column_name: integer|number|date|string}", meta: null })
        ];
    }
    constructor() {
        super(() => new drivers_1.NumberSequence("P", 1), (s) => `[${s}]`, (s, t) => `[${s}].[${t}]`);
        DatabaseServer.instance = this;
    }
    name() { return "FlatFile"; }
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
