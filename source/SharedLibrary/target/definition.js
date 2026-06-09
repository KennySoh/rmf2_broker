"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.STATUS_STRING = exports.POST_METHOD_KEY = exports.ExtError = exports.OP = exports.COMPARE_OPERATOR = exports.ELEMENT_TYPE_LIST = exports.SIMPLE_ELEMENT_LIST = exports.SIMPLE_ELEMENT = void 0;
/**
 * Primitive data type name
 */
exports.SIMPLE_ELEMENT = ["date", "string", "number", "integer", "boolean"];
/**
 * Extended promitive data type
 */
exports.SIMPLE_ELEMENT_LIST = [...exports.SIMPLE_ELEMENT, "email", "password", "phone", "color"];
/**
 * Alias of primitive Data type available in ORCA platform
 */
exports.ELEMENT_TYPE_LIST = exports.SIMPLE_ELEMENT_LIST;
exports.COMPARE_OPERATOR = [["$eq", "=", "equal to"], ["$ne", "!=", "not equal"], ["$gt", ">", "greater than"], ["$gte", ">=", "greater equal"], ["$lt", "<", "less than"], ["$lte", "<=", "less equa"], ["$like", "like", "like"]];
exports.OP = [">=", "<=", "!=", ">", "<", "=", "~"];
class ExtError extends Error {
    constructor(code, msg) {
        super(msg);
        this.code = code;
    }
}
exports.ExtError = ExtError;
exports.POST_METHOD_KEY = ["get", "post", "delete", "put"];
exports.STATUS_STRING = ["created", "connected", "running", "closed", "error", "closing", "deleted", "unknown"];
