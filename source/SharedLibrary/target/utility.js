"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.standard_sync = exports.fixType2 = exports.fixType = exports.getConfigColumn = exports.getGenericConfig = exports.isElement = exports.get_filter = exports.decrypt = exports.encrypt = exports.find = exports.replaceAll = exports.getClassName = exports.getDateTimeStr = exports.isDictionary = exports.isGroupFilter = exports.sequential = void 0;
const crypto_1 = require("crypto");
const logger_1 = require("./logger");
const PROXY = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/data/rmf`;
const customHeaders = {
    "Content-Type": "application/json",
};
const DEBUG = process.argv.filter(x => x === "-debug").length > 0;
const SIZE = 32, PADDING = process.env.PASSWORD_ENCRYPT_KEY || "j ss,dcn,waejc s,b,aFQACNAF.FGDS";
const MONTH = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const local = (0, logger_1.getLog)("local");
const logger = (0, logger_1.getLog)();
function raw_decrypt(encrypted, password, algorithm = "aes-256-gcm") {
    let iv = encrypted.slice(0, SIZE);
    let data = encrypted.slice(SIZE);
    password = (password + PADDING).substr(0, SIZE);
    let decipher = (0, crypto_1.createCipheriv)(algorithm, Buffer.from(password), iv);
    let decrypted = decipher.update(data);
    return Buffer.concat([decrypted, decipher.final()]);
}
function escapeRegExp(str) {
    return str.replace(/([.*+?^=!:${}()|\[\]\/\\])/g, "\\$1");
}
function sequential(...promise) {
    return promise.reduce((previous, task) => {
        return new Promise((resolve, reject) => {
            previous.then(() => {
                task().then(() => resolve()).catch(reject);
            }).catch((ex) => {
                reject();
            });
        });
    }, Promise.resolve());
}
exports.sequential = sequential;
function isGroupFilter(criteria) {
    return Array.isArray(criteria.doc);
}
exports.isGroupFilter = isGroupFilter;
function isDictionary(value) {
    return typeof value === 'object' && value !== null && !Array.isArray(value) && !(value instanceof Date) && !Buffer.isBuffer(value);
}
exports.isDictionary = isDictionary;
function getDateTimeStr(d, fmt) {
    function f(t) {
        return (`0${t}`).substr(-2);
    }
    if (!d)
        return "";
    var yr = d.getFullYear();
    var mth = MONTH[d.getMonth()] || "-";
    var day = f(d.getDate());
    var hr = f(d.getHours());
    var min = f(d.getMinutes());
    var sec = f(d.getSeconds());
    if (fmt == "day") {
        return `${yr}-${mth}-${day}`;
    }
    if (fmt == "time") {
        return `${hr}:${min}:${sec}`;
    }
    if (fmt == "full") {
        return `${yr}-${mth}-${day} ${hr}:${min}:${sec}`;
    }
    if (fmt == "picker") {
        return `${yr}-${mth}-${day} ${hr}:${min}`;
    }
    return d.toISOString();
}
exports.getDateTimeStr = getDateTimeStr;
function getClassName(name) {
    const y = name.split("_").map(x => x.substring(0, 1).toUpperCase() + x.substring(1).toLowerCase());
    if (y.length > 1)
        return y.join("");
    return name;
}
exports.getClassName = getClassName;
function replaceAll(source, find, replace) {
    return source.replace(new RegExp(escapeRegExp(find), "g"), replace);
}
exports.replaceAll = replaceAll;
function find(source, rule) {
    if (!source)
        return false;
    return new RegExp("^" + rule.split("*").map(escapeRegExp).join(".*") + "$").test(source);
}
exports.find = find;
function encrypt(text, password, algorithm = "aes-256-gcm") {
    const iv = (0, crypto_1.randomBytes)(SIZE);
    password = (password + PADDING).substring(0, SIZE);
    let cipher = (0, crypto_1.createCipheriv)(algorithm, Buffer.from(password), iv);
    let encrypted = typeof text === "string" ? cipher.update("@ENCRYPT" + text) : cipher.update(text);
    // Using concatenation 
    encrypted = Buffer.concat([iv, encrypted, cipher.final()]);
    return encrypted;
}
exports.encrypt = encrypt;
function decrypt(encrypted, password, algorithm = "aes-256-gcm") {
    const buf = raw_decrypt(encrypted, password, algorithm);
    const chk = buf.toString();
    if (chk.startsWith("@ENCRYPT")) {
        return chk.substring(8);
    }
    throw "ERROR_ENUM.FORMAT_ERROR";
}
exports.decrypt = decrypt;
function get_filter(c, data) {
    if (isGroupFilter(c)) {
        if (c.key === "$and") {
            return c.doc.reduce((p, d) => {
                return p && get_filter(d, data);
            }, true);
        }
        else {
            return c.doc.reduce((p, d) => {
                return p || get_filter(d, data);
            }, false);
        }
    }
    else {
        const v1 = data[c.key];
        if (v1 === null || !isElement(v1))
            return c.doc.doc === null;
        switch (c.doc.key) {
            case "$eq": return data[c.key] == c.doc.doc;
            case "$gt": return v1 > c.doc.doc;
            case "$gte": return v1 >= c.doc.doc;
            case "$lt": return v1 < c.doc.doc;
            case "$lte": return v1 <= c.doc.doc;
            case "$ne": return v1 != c.doc.doc;
            case "$like": {
                const m = data[c.key], n = c.doc.doc;
                if (m === null && n === null)
                    return true;
                const ms = `${m}`, ns = `${n}`;
                const y = find(ms, ns);
                return y;
            }
        }
    }
}
exports.get_filter = get_filter;
function isElement(value) {
    if (Array.isArray(value))
        return false;
    if (typeof value === "function")
        return false;
    if (typeof value === "object" && !(value instanceof Date))
        return false;
    return true;
}
exports.isElement = isElement;
function getGenericConfig(str) {
    const e = str.split(';');
    let open = false, buffer;
    const pkg = e.slice(1).reduce((p, c) => {
        if (!open && c.startsWith('"')) {
            if (c.endsWith('"')) {
                p.push(c.substring(1, c.length - 1));
                return p;
            }
            open = true;
            buffer = [c.substring(1)];
            return p;
        }
        if (open) {
            if (c.endsWith('"')) {
                buffer.push(c.substring(c.length - 1));
                p.push(buffer.join(';'));
                buffer = [];
                return p;
            }
            else {
                buffer.push(c);
                return p;
            }
        }
        p.push(c);
        return p;
    }, []);
    const json = pkg.reduce((x, y) => {
        const m = y.indexOf('=');
        if (m < 0)
            return x;
        const key = y.substring(0, m), val = y.substring(m + 1);
        x[key.trim().toLowerCase()] = val;
        return x;
    }, {});
    return { driver: e[0], config: json };
}
exports.getGenericConfig = getGenericConfig;
function __read(v, cb, def) {
    if (v.length === 0)
        return def || null;
    try {
        return cb(v);
    }
    catch (ex) {
        return null;
    }
}
function getConfigColumn(c, value) {
    const val = value;
    if (val === undefined || val === null)
        return null;
    switch (c.type) {
        case "boolean": return val === "1" || val === "true";
        case "options": return __read(val, JSON.parse, []);
        case "complex": return __read(val, JSON.parse, {});
        case "integer": return __read(val, (v) => { const a = parseInt(v); return isNaN(a) ? null : a; });
        case "number": return __read(val, (v) => { const a = parseFloat(v); return isNaN(a) ? null : a; });
        case "date": return __read(val, (v) => new Date(v));
        default: return val;
    }
}
exports.getConfigColumn = getConfigColumn;
function fixType(s) {
    if (!s)
        return undefined;
    if (s === "string" || s === "object" || s === "array" || s === "number")
        return s;
    return "string";
}
exports.fixType = fixType;
function fixType2(s) {
    if (!s)
        return undefined;
    if (s === "string" || s === "object" || s === "array" || s === "number" || s === "boolean")
        return s;
    return "string";
}
exports.fixType2 = fixType2;
function standard_sync(s, cur = {}) {
    return s.reduce((p, c) => {
        p[c] = "del";
        return p;
    }, cur);
}
exports.standard_sync = standard_sync;
