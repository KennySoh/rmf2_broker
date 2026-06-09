"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.NumberSequence = exports.ParamSequence = exports.iSequence = exports.DbStatement = exports.DbTransact = void 0;
exports.filterCondition = filterCondition;
exports.parseStatement = parseStatement;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const node_sql_parser_1 = require("node-sql-parser");
const parser = new node_sql_parser_1.Parser();
function preg_quote(str, delimiter = null) {
    return (str + '').replace(new RegExp('[.\\\\+*?\\[\\^\\]$(){}=!<>|:\\' + (delimiter || '') + '-]', 'g'), '\\$&');
}
function globStringToRegex(str) {
    return new RegExp(preg_quote(str).replace(/\\\*/g, '.*').replace(/\\\?/g, '.'), 'g');
}
function generate(data) {
    if (data.operator == 'AND' || data.operator == 'OR') {
        var left = generate(data.left), right = generate(data.right);
        return data.operator == 'AND' ? { key: "$and", doc: [left, right] } : { key: "$or", doc: [left, right] };
    }
    var op = "$eq";
    switch (data.operator) {
        case ">=":
            op = "$gte";
            break;
        case "<=":
            op = "$lte";
            break;
        case ">":
            op = "$gt";
            break;
        case "<":
            op = "$lt";
            break;
        case "!=":
            op = "$ne";
            break;
        case "like":
            op = "$like";
            break;
    }
    return { key: data.left.column || data.left.value, doc: op == "$like" ? globStringToRegex(data.right.value) : data.right.value };
}
function filterCondition(data, criteria) {
    if (!criteria)
        return true;
    if (Array.isArray(criteria.doc)) {
        if (criteria.key == "$and") {
            return criteria.doc.reduce((p, c) => {
                return p && filterCondition(data, c);
            }, true);
        }
        else {
            return criteria.doc.reduce((p, c) => {
                return p || filterCondition(data, c);
            }, false);
        }
    }
    else {
        var field = data[criteria.key];
        if ((0, sharedlibrary_1.isElement)(field)) {
            switch (criteria.doc.key) {
                case "$eq": return field == criteria.doc.doc;
                case "$gt": return field == null || criteria.doc.doc == null ? false : field > criteria.doc.doc;
                case "$lt": return field == null || criteria.doc.doc == null ? false : field < criteria.doc.doc;
                case "$gte": return field == null || criteria.doc.doc == null ? false : field >= criteria.doc.doc;
                case "$lte": return field == null || criteria.doc.doc == null ? false : field <= criteria.doc.doc;
                case "$ne": return field != criteria.doc.doc;
            }
            return false;
        }
        else {
            return true;
        }
    }
}
function parseStatement(statement) {
    try {
        var config = parser.astify(statement);
        var from = (config.from || [])[0];
        return [from.table, {
                criteria: config.where ? generate(config.where) : undefined,
                order: config.orderby && config.orderby[0] ? {
                    field: config.orderby[0].expr.column || config.orderby[0].expr.value,
                    ascending: config.orderby[0].type == "ASC"
                } : undefined,
                pagination: config.limit ? {
                    page_size: (config.limit.value[0] || {}).value || 10,
                    current_page: 0
                } : undefined
            },
            config.columns[0] === "*" ? null : config.columns.map(c => ({ id: c.expr.column, name: c.as || c.expr.columm }))
        ];
    }
    catch (ex) {
        throw ex;
    }
}
class DbTransact {
}
exports.DbTransact = DbTransact;
class DbStatement {
}
exports.DbStatement = DbStatement;
class iSequence {
    constructor() {
        this._parameters = [];
    }
    get parameters() { return this._parameters; }
}
exports.iSequence = iSequence;
class ParamSequence extends iSequence {
    constructor(text = "?") {
        super();
        this.text = text;
    }
    process(v) {
        this.parameters.push({ name: this.text, value: v });
        return this.text;
    }
}
exports.ParamSequence = ParamSequence;
class NumberSequence extends ParamSequence {
    constructor(text = "P", count = 0, prefix = "@") {
        super(text);
        this.prefix = prefix;
        this.counter = count;
    }
    process(v) {
        var id = this.text + this.counter++;
        this.parameters.push({ name: id, value: v });
        return this.prefix + id;
    }
}
exports.NumberSequence = NumberSequence;
