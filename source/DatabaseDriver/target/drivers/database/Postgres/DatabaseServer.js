"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DatabaseDriver = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const DataConnection_1 = require("./DataConnection");
const utility_1 = require("./utility");
const sharedlibrary_2 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
const fn = (s) => (s.isPK ? "A" : "Z") + s.name.toLowerCase();
function getType(s) {
    switch (s.type) {
        case "boolean": return "boolean";
        case "date": return "timestamp with time zone";
        case "integer": return "integer";
        case "number": return "float";
        case "string": {
            switch (s.SubType) {
                case "email":
                case "phone":
                case "string": return "character varying(260)";
                default: return "text";
            }
        }
        case "options": return "text[]";
        case "dropdown": return "character varying(" + s.options.reduce((p, c) => Math.max(p, c.length), 128) + ")";
        case "arrayModel": return "jsonb[]";
        case "complex":
        case "complexModel": return "jsonb not null";
        default: return "text";
    }
}
class DatabaseDriver extends drivers_1.DbDriver {
    getSchema(connection, schema, table) {
        return new Promise((res, rej) => {
            var key = null;
            const param = this.sequence();
            var sql = `
            SELECT cols.table_schema, cols.table_name,cols.column_name,cols.data_type,x.column_name as key,COLS.udt_name, COLS.character_maximum_length as LEN
FROM information_schema.columns as COLS
left join (select distinct a.table_catalog,a.table_schema,a.table_name,b.column_name from information_schema.table_constraints as a
left join information_schema.constraint_column_usage as b
on a.table_catalog=b.table_catalog and a.table_name=b.table_name 
where a.constraint_type in ('PRIMARY KEY','UNIQUE')) as X
on COLS.table_name=x.table_name and x.column_name=cols.column_name
and cols.table_schema=x.table_schema and cols.table_catalog=x.table_catalog
where cols.table_schema!='pg_catalog'
and cols.table_schema!='information_schema' and cols.table_name = ${param.process(table)}`;
            sql = sql + ` and cols.table_schema = ${param.process(schema)}`;
            const t = drivers_1.DbConnection.connections[connection];
            if (!t)
                return rej("connection not found");
            t.connect().then(t => {
                t.raw_search(sql, param).then(o => {
                    const x = (o === null || o === void 0 ? void 0 : o.data) || [];
                    const pks = [];
                    const y2 = x.map(y => {
                        var tt = null;
                        switch (y.data_type.toLowerCase()) {
                            case "boolean": return new sharedlibrary_1.ColumnBoolean(y.column_name, y.key !== null);
                            case "bigint":
                            case "bit":
                            case "int":
                            case "smallint":
                            case "tinyint": return new sharedlibrary_1.ColumnInteger(y.column_name, y.key !== null);
                            case "numeric":
                            case "decimal":
                            case "smallmoney":
                            case "money":
                            case "float":
                            case "double":
                            case "real": return new sharedlibrary_1.ColumnFloat(y.column_name, y.key !== null);
                            case "date":
                            case "timestamp":
                            case "timestamptz": return new sharedlibrary_1.ColumnDate(y.column_name, y.key !== null);
                            case "jsonb": return new sharedlibrary_2.ColumnComplex(y.column_name, []);
                            case "array": {
                                const u = y.udt_name || "".toLowerCase();
                                if (u === "jsonb")
                                    return new sharedlibrary_2.ColumnComplexArray(y.column_name, []);
                                if (u.endsWith("text") || u.endsWith("char")) {
                                    return new sharedlibrary_2.ColumnOptions(y.column_name, [], false);
                                }
                                throw new Error("postgres array subtype " + u + " is not supported");
                            }
                            default: return new sharedlibrary_1.ColumnString(y.column_name, y.LEN ? "string" : "multiline", y.LEN === null ? undefined : y.LEN, y.key !== null);
                        }
                    });
                    res({ connection, schema, table, readonly: false, column: y2 });
                }).catch(err => {
                    logger.error(err);
                    rej("err get schema");
                });
            }).catch(rej);
        });
    }
    createSql(table) {
        const tn = `"${table.schema}"."${table.table}"`;
        const x = Object.values(table.columns.reduce((p, c) => {
            p[c.name] = c;
            return p;
        }, {})).sort((a, b) => { return fn(a) > fn(b) ? 1 : -1; });
        const pk = table.columns.filter(x => x.isPK);
        const r = `CREATE TABLE ${tn}(
${x.map(k => `    "${k.name}" ${getType(k)} ${k.isPK ? "NOT NULL" : ""}`).join(",\n")}
);
${pk.length ?
            `ALTER TABLE ONLY ${tn} ADD CONSTRAINT "${(0, sharedlibrary_1.replaceAll)(table.schema + "_" + table.table, " ", "_")}_KEY" PRIMARY KEY (
 ${pk.map(x => `"${x.name}"`).join(", ")}
);` : ""}

`;
        return r;
    }
    parseSql(sql) {
        const start = sql.toLowerCase().indexOf("create table");
        if (start < 0)
            throw new Error("create table script not found");
        const s = (0, utility_1.take)(sql);
        return s;
    }
    getName(s) {
        const ind = s.indexOf('"');
        var ind2 = s.indexOf('.');
        if (ind2 > ind && ind >= 0)
            ind2 = s.indexOf(".", ind);
        const sc = s.substring(0, ind2), t = s.substring(ind2 + 1);
        function m(s) {
            s = s.trim();
            if (s.startsWith('"') && s.endsWith('"')) {
                return s.substring(1, s.length - 2);
            }
            return s;
        }
        return {
            schema: m(sc), table: m(t)
        };
    }
    _config() {
        return [
            new sharedlibrary_1.ColumnInteger("port", undefined, { required: true }),
            new sharedlibrary_1.ColumnString("userName", "string", 128, undefined, { required: true }),
            new sharedlibrary_1.ColumnString("password", "password", undefined, undefined, { required: true }),
            new sharedlibrary_1.ColumnString("database", "string", 128, undefined, { required: true }),
        ];
    }
    constructor() {
        super(() => new drivers_1.NumberSequence("", 1, "$"), (s) => `"${s}"`, (s, t) => `"${s}"."${t}"`);
    }
    name() { return "Postgres"; }
    create(name, config) {
        const conn = new DataConnection_1.DatabaseConnection(name, this, config);
        return new Promise((res, rej) => {
            res(conn);
        });
    }
}
exports.DatabaseDriver = DatabaseDriver;
