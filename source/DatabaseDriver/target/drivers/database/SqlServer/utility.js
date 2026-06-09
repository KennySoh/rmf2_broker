"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.isSqlServerType = isSqlServerType;
exports.get_param = get_param;
exports.Convert = Convert;
exports.nodeType = nodeType;
exports.take = take;
const tedious_1 = require("tedious");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const definition_1 = require("./definition");
const logger = (0, sharedlibrary_1.getLog)("local");
const glo = (0, sharedlibrary_1.getLog)();
function isSqlServerType(s) {
    return definition_1.SQLServerDataTypeString.map(s => s).indexOf(s.toLowerCase()) >= 0;
}
function get_param(req, seq, types) {
    seq.parameters.forEach((rw, i) => {
        var typ = tedious_1.TYPES.Null;
        if (rw.value !== null) {
            switch (typeof rw.value) {
                case "bigint":
                    typ = tedious_1.TYPES.BigInt;
                    break;
                case "boolean":
                    typ = tedious_1.TYPES.TinyInt;
                    break;
                case "number":
                    typ = Number.isInteger(rw.value) ? tedious_1.TYPES.Int : tedious_1.TYPES.Float;
                    break;
                case "string":
                    typ = tedious_1.TYPES.VarChar;
                    break;
                case "undefined":
                    typ = tedious_1.TYPES.Null;
                    break;
                default:
                    if (rw.value instanceof Date)
                        typ = tedious_1.TYPES.DateTime;
                    break;
            }
        }
        else {
            const st = types[i];
            switch (st) {
                case "boolean":
                    typ = tedious_1.TYPES.TinyInt;
                    break;
                case "date":
                    typ = tedious_1.TYPES.DateTime;
                    break;
                case "number":
                    typ = tedious_1.TYPES.Float;
                    break;
                case "integer":
                    typ = tedious_1.TYPES.Int;
                    break;
                default:
                    typ = tedious_1.TYPES.VarChar;
                    ;
            }
        }
        req.addParameter(rw.name, typ, rw.value);
    });
}
function Convert(s) {
    switch (s) {
        case "Binary":
        case "TVP":
        case "UDT":
        case "UniqueIdentifier":
        case "VarBinary":
        case "Image":
        case "Null":
        case "Xml":
            logger.error(s);
            return "string";
        //throw new Error("unsupported data type")
        case "BigInt":
        case "Bit":
        case "Int":
        case "SmallInt":
        case "TinyInt": return "integer";
        case "Date":
        case "DateTime2":
        case "DateTime":
        case "DateTimeOffset":
        case "SmallDateTime":
        case "Time": return "date";
        case "Decimal":
        case "Float":
        case "Money":
        case "Numeric":
        case "Real":
        case "SmallMoney": return "number";
        case "NChar":
        case "NText":
        case "NVarChar":
        case "Text":
        case "VarChar":
        case "Char": return "string";
    }
    if (s.endsWith("N")) {
        return Convert(s.substring(0, s.length - 1));
    }
    return "string";
}
function nodeType(name, t, pk, len) {
    switch (t.toLowerCase()) {
        case "nvarchar":
        case "varchar": return new sharedlibrary_1.ColumnString(name, "string", len || 260, !!pk);
        case "text": return new sharedlibrary_1.ColumnString(name, "multiline", undefined, !!pk);
        case "decimal":
        case "numeric":
        case "float": return new sharedlibrary_1.ColumnFloat(name, !!pk);
        case "uniqueidentifier": return new sharedlibrary_1.ColumnString(name, "string", 64, !!pk);
        case "datetime": return new sharedlibrary_1.ColumnDate(name, !!pk);
        case "tinyint":
        case "bigint":
        case "smallint":
        case "int": return new sharedlibrary_1.ColumnInteger(name, !!pk);
    }
    return new sharedlibrary_1.ColumnString(name, "multiline", undefined, !!pk);
}
function take(_sql) {
    const st1 = _sql.toLowerCase();
    const st = st1.indexOf("create table");
    const st2 = st1.indexOf("create ", st + 1);
    const sql = _sql.substring(st, st2 < 0 ? undefined : st2);
    var m = sql.indexOf("(");
    var n1 = sql.lastIndexOf(")");
    var n2 = sql.lastIndexOf("CONSTRAINT");
    const n = n2 < 0 ? n1 : n2;
    const name = sql.substring(12, m).trim();
    const x1 = sql.substring(m + 1, n).split(',').map(k => k.trim()).filter(x => x.startsWith('['));
    const x = x1.map(a => {
        var k = a.indexOf("]");
        var m = a.indexOf(']', k + 1);
        var f1 = a.substring(1, k).trim();
        var f3 = a.substring(k + 3, m).trim().toLowerCase();
        const f4 = isSqlServerType(f3) ? f3 : null;
        if (f4 === null)
            throw new Error("data type for SQL server, " + f3);
        const tag = a.substring(m + 1);
        if (tag.indexOf(')') >= 0) {
            var t = (tag.substring(1, tag.indexOf(')')));
            return nodeType(f1, f4, false, parseInt(t));
        }
        return nodeType(f1, f4, false);
    });
    var s = name.indexOf(".");
    const u = name.indexOf('[');
    const arr = [];
    if (u === 0) {
        const ed = name.indexOf(']', u);
        arr.push(name.substring(1, ed));
        if (s > ed) {
            const ss = name.substring(s + 1).trim();
            if (ss.startsWith("[") && ss.endsWith("]")) {
                arr.push(ss.substring(1, ss.length - 1));
            }
            else {
                arr.push(ss);
            }
        }
    }
    else {
        arr.push(s < 0 ? name : name.substring(0, s));
        if (s >= 0) {
            const ss = name.substring(s + 1).trim();
            if (ss.startsWith("[") && ss.endsWith("]")) {
                arr.push(ss.substring(1, ss.length - 1));
            }
            else {
                arr.push(ss);
            }
        }
    }
    if (n2) {
        const st = sql.indexOf("(", n2);
        const ed = sql.indexOf(")", st);
        const stm = sql.substring(st + 1, ed);
        stm.split(",").forEach(x1 => {
            const y = x1.trim();
            if (y.startsWith("[")) {
                const q = y.indexOf("]");
                const qq = y.substring(1, q).trim();
                x.filter(q => q.name === qq).forEach(x => x.PK = true);
            }
        });
    }
    glo.log("created table", arr[arr.length - 1]);
    return {
        name: arr[arr.length - 1], field: x, schema: arr.length > 1 ? arr[0] : ""
    };
}
