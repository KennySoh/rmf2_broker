"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseServer = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DataConnection_1 = require("./DataConnection");
const drivers_1 = require("@rmf/drivers");
class DatabaseServer extends drivers_1.DbDriver {
    getSchema(connection, schema, table) {
        return new Promise((res, rej) => {
            const c1 = drivers_1.DbConnection.connections[connection];
            if (!c1)
                return rej("connection not found");
            c1.connect().then(_c => {
                const c = _c;
                if (!c)
                    return rej("connection not connected");
                c.schema(schema, table).then(a => {
                    res({ connection, schema: "", table, readonly: false, column: (a.columns || []).map(x => {
                            switch (x.type) {
                                case "boolean": return new sharedlibrary_1.ColumnBoolean(x.name, x.name === "_id");
                                case "date": return new sharedlibrary_1.ColumnDate(x.name, x.name === "_id");
                                case "integer": return new sharedlibrary_1.ColumnInteger(x.name, x.name === "_id");
                                case "number": return new sharedlibrary_1.ColumnFloat(x.name, x.name === "_id");
                                case "object": return new sharedlibrary_1.ColumnComplex(x.name, []);
                                case "arrayobj": return new sharedlibrary_1.ColumnComplexArray(x.name, []);
                                case "arraystr": return new sharedlibrary_1.ColumnOptions(x.name, []);
                            }
                            return new sharedlibrary_1.ColumnString(x.name, "multiline", undefined, x.name === "_id");
                        }) });
                }).catch(rej);
            }).catch(rej);
        });
    }
    parseSql(sql) {
        throw new Error("Method not implemented.");
    }
    createSql(table) {
        throw new Error("Method not implemented.");
    }
    _config() {
        return [new sharedlibrary_1.ColumnString("host", undefined, 260, false, { required: true }),
            new sharedlibrary_1.ColumnInteger("port"),
            new sharedlibrary_1.ColumnString("database", undefined, 260, false, { required: true }),
            new sharedlibrary_1.ColumnInteger("poolSize"),
            new sharedlibrary_1.ColumnFile("TLSCAFile"),
            new sharedlibrary_1.ColumnBoolean("allowInvalidHost"),
            new sharedlibrary_1.ColumnFile("tlsCertificateKeyFile"),
            new sharedlibrary_1.ColumnString("tlsCertificateKeyFilePassword", "password"),
            new sharedlibrary_1.ColumnString("authuser"),
            new sharedlibrary_1.ColumnString("authpassword", "password"),
            new sharedlibrary_1.ColumnDropdown("authMechanism", ["", "DEFAULT", "GSSAPI", "PLAIN", "MONGODB-X509", "MONGODB-CR", "SCRAM-SHA-1", "SCRAM-SHA-256"]),
            new sharedlibrary_1.ColumnString("authSource"),
            new sharedlibrary_1.ColumnString("signature"),
            new sharedlibrary_1.ColumnDropdown("protocol", ["", "srv"])
        ];
    }
    create(name, config) {
        return Promise.resolve(new DataConnection_1.DatabaseConnection(name, this, config));
    }
    getName(s) {
        return { schema: null, table: s };
    }
    name() {
        return "MongoDB";
    }
    get IsFixSchema() {
        return false;
    }
    constructor() {
        super(() => new drivers_1.NumberSequence("P", 1), (s) => `"${s}"`, (s, t) => t);
    }
}
exports.DatabaseServer = DatabaseServer;
