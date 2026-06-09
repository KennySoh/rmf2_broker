"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.convert = convert;
exports.IsPostgresType = IsPostgresType;
exports.nodeType = nodeType;
exports.take = take;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const pg_1 = require("pg");
const definition_1 = require("./definition");
const drivers_1 = require("@rmf/drivers");
function convert(s) {
    switch (s) {
        case pg_1.types.builtins.BOOL: return "boolean";
        case pg_1.types.builtins.FLOAT4:
        case pg_1.types.builtins.FLOAT8:
        case pg_1.types.builtins.MONEY:
        case pg_1.types.builtins.NUMERIC: return "number";
        case pg_1.types.builtins.INT2:
        case pg_1.types.builtins.INT4:
        case pg_1.types.builtins.INT8:
        case pg_1.types.builtins.BIT: return "integer";
        case pg_1.types.builtins.DATE:
        case pg_1.types.builtins.TIME:
        case pg_1.types.builtins.TIMESTAMP:
        case pg_1.types.builtins.TIMESTAMPTZ: return "date";
        case pg_1.types.builtins.JSONB:
        case pg_1.types.builtins.JSON: return "object";
        default:
            return "string";
    }
}
function IsPostgresType(s) {
    return definition_1.PostgresDataTypeString.filter(x => x === s.toLowerCase()).length > 0;
}
function nodeType(name, t, pk, len) {
    switch (t) {
        case "bit":
        case "boolean": return new sharedlibrary_1.ColumnBoolean(name, !!pk);
        //"smallmoney","money","float","double","real","date","timestamp","timestamp",
        //"character","cstring","varchar"
        case "char":
        case "character":
        case "varchar": return new sharedlibrary_1.ColumnString(name, "string", len || 260, !!pk);
        case "json":
        case "jsonb": return new sharedlibrary_1.ColumnComplex(name, []);
        case "cstring": return new sharedlibrary_1.ColumnString(name, "multiline", undefined, !!pk);
        case "decimal":
        case "numeric":
        case "money":
        case "double":
        case "smallmoney":
        case "real":
        case "float": return new sharedlibrary_1.ColumnFloat(name, !!pk);
        case "timestamp":
        case "date": return new sharedlibrary_1.ColumnDate(name, !!pk);
        case "integer":
        case "tinyint":
        case "bigint":
        case "smallint":
        case "int": return new sharedlibrary_1.ColumnInteger(name, !!pk);
    }
}
function take(_sql) {
    var cmd = "";
    const c = _sql.split("\n").map(x => x.trim()).filter(x => x.length && !x.startsWith("--")).reduce((p, c) => {
        cmd = cmd + c + " ";
        if (c.endsWith(";")) {
            p.push(cmd.trim());
            cmd = "";
        }
        return p;
    }, []);
    if (cmd.length)
        c.push(cmd);
    function getColumn(s) {
        s = s.trim();
        var col = s.indexOf(' ');
        if (s.startsWith('"')) {
            const i2 = s.indexOf('"', 1);
            col = s.indexOf(' ', i2 + 1);
        }
        var typ = s.substring(col + 1).trim().split(" ")[0];
        const y = typ.indexOf('(');
        var name = s.substring(0, col).trim();
        if (name.startsWith('"') && name.endsWith('"'))
            name = name.substring(1, name.length - 1);
        return { name, type: y < 0 ? typ : typ.substring(0, y), key: false };
    }
    const tables = {};
    c.forEach(x => {
        if (x.startsWith("CREATE TABLE")) {
            const ind = x.indexOf("(");
            const n = x.substring(13, ind);
            const i1 = n.indexOf('"', 1);
            var ind2 = n.indexOf(".");
            if (ind2 > i1)
                ind2 = n.indexOf(".", i1);
            var schema = n.substring(0, ind2).trim(), table = n.substring(ind2 + 1).trim();
            if (table.startsWith('"') && table.endsWith('"'))
                table = table.substring(1, table.length - 1);
            var field = x.substring(ind + 1);
            field = field.substring(0, field.length - 2);
            var end = (field[0] === '"') ? field.indexOf(',', field.indexOf('"', 1)) : field.indexOf(","), start = 0;
            const arr = [];
            while (end >= 0) {
                arr.push(getColumn(field.substring(start, end)));
                while (field[end] === ' ')
                    end = end + 1;
                start = end + 1;
                end = (field[start] === '"') ? field.indexOf(',', field.indexOf('"', start)) : field.indexOf(",", start);
            }
            arr.push(getColumn(field.substring(start)));
            tables[schema.trim() + "\t" + table.trim()] = arr;
        }
        else {
            x = x.replace("ALTER TABLE ONLY", "ALTER TABLE");
            const pk = x.indexOf("PRIMARY KEY");
            if (x.startsWith("ALTER TABLE") && pk >= 0) {
                var field = x.substring(12).trim();
                var end = (field[0] === '"') ? field.indexOf('.', field.indexOf('"', 1)) : field.indexOf("."), start = 0;
                const sc = (field.substring(0, end)).trim();
                end++;
                while (field[end] === ' ')
                    end = end + 1;
                var end2 = (field[end] === '"') ? field.indexOf(' ', field.indexOf('"', end + 1)) : field.indexOf(" ", end);
                const t = field.substring(end, end2);
                var tab = (t.startsWith('"') && t.endsWith('"') ? t.substring(1, t.length - 1) : t).trim();
                const pk1 = x.indexOf("(", pk + 1);
                const pk2 = x.indexOf(")", pk1);
                const pp = JSON.parse(`[${x.substring(pk1 + 1, pk2)}]`);
                pp.forEach(x => {
                    (tables[sc + "\t" + tab]).filter(a => a.name === x).forEach(y => y.key = true);
                });
            }
        }
    });
    return Object.entries(tables).map(x => {
        const t = x[0].split('\t');
        return new drivers_1.CustomTable("`${driver}`", t[1], t[0], false, true, x[1].map(e => nodeType(e.name, e.type, e.key)));
    });
}
