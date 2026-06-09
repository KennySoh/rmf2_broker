"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseServer = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DataConnection_1 = require("./DataConnection");
const drivers_1 = require("@rmf/drivers");
class DatabaseServer extends drivers_1.DbDriver {
    getSchema(connection, schema, table) {
        const conn = drivers_1.DbConnection.connections[connection];
        if (!conn)
            return Promise.reject("no connection");
        return new Promise(res => {
            conn.raw_search("select * from a", new drivers_1.NumberSequence()).then(x => {
                const c = ((x === null || x === void 0 ? void 0 : x.column) || []).map(e => {
                    switch (e.type) {
                        case "boolean": return new sharedlibrary_1.ColumnBoolean(e.name);
                        case "date": return new sharedlibrary_1.ColumnDate(e.name);
                        case "integer": return new sharedlibrary_1.ColumnInteger(e.name);
                        case "number": return new sharedlibrary_1.ColumnFloat(e.name);
                        case "string": return new sharedlibrary_1.ColumnString(e.name, "string");
                        case "array": return new sharedlibrary_1.ColumnOptions(e.name, []);
                        case "object": return new sharedlibrary_1.ColumnComplex(e.name, []);
                    }
                });
                return res({ connection, table, schema, readonly: true, column: c });
            });
        });
    }
    getName(s) {
        return { schema: "master", table: "table01" };
    }
    createSql(table) {
        return "";
    }
    _config() {
        return [
            new sharedlibrary_1.ComplexModel("auth", {
                child: [
                    new sharedlibrary_1.ColumnString("userId"),
                    new sharedlibrary_1.ColumnString("password", "password"),
                    new sharedlibrary_1.ColumnString("authUrl"),
                    new sharedlibrary_1.ColumnString("ClientId"),
                    new sharedlibrary_1.ColumnString("ClientSecret"),
                    new sharedlibrary_1.ColumnInteger("Interval")
                ]
            }),
            new sharedlibrary_1.ColumnString("scope"),
            new sharedlibrary_1.ColumnComplex("headers", []),
            new sharedlibrary_1.ColumnString("body", "multiline"),
            new sharedlibrary_1.ColumnDropdown("method", ["get", "post", "delete", "put", "patch"]),
            new sharedlibrary_1.ColumnString("callback", "multiline")
        ];
    }
    constructor() {
        super(() => new drivers_1.NumberSequence("P", 1), (s) => `"${s}"`, (s, t) => `"${s}"."${t}]"`);
        DatabaseServer.instance = this;
    }
    name() { return "RestApi"; }
    parseSql(sql) {
        return [];
    }
    create(name, config) {
        return new Promise((res, rej) => {
            const d = new DataConnection_1.DatabaseConnection(name, this, config);
            d.initiate().then(ok => {
                res(d);
            });
        });
    }
}
exports.DatabaseServer = DatabaseServer;
