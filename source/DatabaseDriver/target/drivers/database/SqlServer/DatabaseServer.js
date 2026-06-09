"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseServer = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DataConnection_1 = require("./DataConnection");
const utility_1 = require("./utility");
const drivers_1 = require("@rmf/drivers");
const fn = (s) => (s.isPK ? "A" : "Z") + s.name.toLowerCase();
function getType(s) {
    switch (s.type) {
        case "boolean": return "[bit]";
        case "date": return "[datetime]";
        case "integer": return "[int]";
        case "number": return "[float]";
        case "string": {
            switch (s.SubType) {
                case "email":
                case "phone":
                case "string": return "[varchar](260)";
                default: return "[text]";
            }
        }
    }
}
class DatabaseServer extends drivers_1.DbDriver {
    getSchema(connection, schema, table) {
        return new Promise((res, rej) => {
            const conn = drivers_1.DbConnection.connections[connection];
            if (!conn)
                return rej("connection not found");
            const db = this.sequence();
            const v1 = db.process(schema);
            const v2 = db.process(table);
            const sql = `SELECT distinct c.TABLE_SCHEMA,c.TABLE_NAME , c.COLUMN_NAME,c.DATA_TYPE,KEYs, c.CHARACTER_MAXIMUM_LENGTH LEN FROM INFORMATION_SCHEMA.COLUMNS c left join
(select k.TABLE_CATALOG, k.TABLE_NAME,k.COLUMN_NAME as KEYs from information_schema.key_column_usage k
join information_schema.table_constraints t on 
t.constraint_type in ('UNIQUE','PRIMARY KEY') and t.constraint_name=k.constraint_name ) X
on c.TABLE_CATALOG=x.TABLE_CATALOG and c.TABLE_NAME=x.TABLE_NAME
and c.COLUMN_NAME=x.keys where TABLE_SCHEMA = ${v1} and c.TABLE_NAME = ${v2}`;
            conn.connect().then(conn => {
                if (!conn)
                    return rej("unable to connect");
                conn.raw_search(sql, db).then(data => {
                    conn.close().finally(() => {
                        if (!data)
                            return rej("database error");
                        const cols = data.data.map(d => {
                            switch (d.DATA_TYPE) {
                                case "bigint":
                                case "bit":
                                case "int":
                                case "smallint":
                                case "tinyint": return new sharedlibrary_1.ColumnInteger(d.COLUMN_NAME, !!d.KEYs);
                                case "numeric":
                                case "decimal":
                                case "smallmoney":
                                case "money":
                                case "float":
                                case "real": return new sharedlibrary_1.ColumnFloat(d.COLUMN_NAME, !!d.KEYs);
                                case "date":
                                case "datetime2":
                                case "datetime": return new sharedlibrary_1.ColumnDate(d.COLUMN_NAME, !!d.KEYs);
                                default: return new sharedlibrary_1.ColumnString(d.COLUMN_NAME, d.LEN ? "string" : "multiline", d.LEN, !!d.KEYs);
                            }
                        });
                        res({ connection, schema, table, column: cols, readonly: false });
                    });
                });
            });
        });
    }
    createSql(table) {
        const x = Object.values(table.columns.reduce((p, c) => {
            p[c.name] = c;
            return p;
        }, {})).sort((a, b) => { return fn(a) > fn(b) ? 1 : -1; });
        const pk = table.columns.filter(x => x.isPK);
        const r = `CREATE TABLE [${table.schema}].[${table.table}](
${x.map(k => `    [${k.name}] ${getType(k)} ${k.isPK ? "NOT NULL" : ""}`).join(",\n")}${pk.length ? `,\n    CONSTRAINT [PK_${table.schema}_${table.table}] PRIMARY KEY CLUSTERED (
${pk.map(c => `        [${c.name}] ASC`).join(",\n")}
    )` : ""}
)`;
        return r;
    }
    _config() {
        return [
            new sharedlibrary_1.ColumnString("userName", "string", 128),
            new sharedlibrary_1.ColumnString("password", "password"),
            new sharedlibrary_1.ColumnInteger("port"),
            new sharedlibrary_1.ColumnString("database", "string", 128, undefined, { required: true })
        ];
    }
    __get(s) {
        if (s.startsWith("[")) {
            const ind = s.indexOf("]");
            s = s.substring(1, ind);
        }
        if (s.startsWith('"')) {
            const ind = s.indexOf('"');
            s = s.substring(1, ind);
        }
        return s;
    }
    getName(s) {
        s = s.trim();
        var indx = s.indexOf(".");
        if (s.startsWith("[")) {
            var ind = s.indexOf("]");
            indx = s.indexOf(".", ind);
        }
        if (indx < 0 && s.startsWith("[")) {
            var ind = s.indexOf('"');
            indx = s.indexOf('"', ind + 1);
            indx = indx >= 0 ? s.indexOf(".", indx) : -1;
        }
        if (indx >= 0) {
            const sc = this.__get(s.substring(0, indx)), ta = this.__get(s.substring(indx + 1));
            return {
                schema: sc, table: ta
            };
        }
        else {
            return { schema: null, table: this.__get(s) };
        }
    }
    constructor() {
        super(() => new drivers_1.NumberSequence("P", 1), (s) => `[${s}]`, (s, t) => `[${s}].[${t}]`);
        DatabaseServer.instance = this;
    }
    name() { return "SQLServer"; }
    parseSql(sql) {
        const start = sql.toLowerCase().indexOf("create table");
        if (start < 0)
            throw new Error("create table script not found");
        const s = (0, utility_1.take)(sql);
        return [new drivers_1.CustomTable("`${driver}`", s.name, s.schema, false, true, s.field)];
    }
    create(name, config) {
        const conn = new DataConnection_1.DatabaseConnection(name, this, config);
        return new Promise((res, rej) => {
            res(conn);
        });
    }
}
exports.DatabaseServer = DatabaseServer;
