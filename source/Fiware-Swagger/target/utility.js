"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getData = exports.fix = exports.replaceWithEnvVars = exports.updateSwagger = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const fs_1 = __importDefault(require("fs"));
const path_1 = __importDefault(require("path"));
const logger = (0, sharedlibrary_1.getLog)();
function updateSwagger(...hostname) {
    return hostname.filter(x => { var _a; return (_a = x.url) === null || _a === void 0 ? void 0 : _a.length; });
}
exports.updateSwagger = updateSwagger;
function replaceWithEnvVars(text) {
    return text.replace(/\$\{(\w+)\}/g, (match, variable) => {
        return process.env[variable] || match;
    });
}
exports.replaceWithEnvVars = replaceWithEnvVars;
function fix(k) {
    if (typeof k === "object") {
        return Object.entries(k).reduce((p, c) => {
            p[c[0]] = fix(c[1]);
            return p;
        }, {});
    }
    if (typeof k === "string") {
        return replaceWithEnvVars(k);
    }
}
exports.fix = fix;
function getData(uri) {
    const u = uri.trim().toUpperCase();
    return new Promise(res => {
        if (u.startsWith("HTTP://") || u.startsWith("HTTPS://")) {
            return fetch(uri).then(o => {
                o.json().then(x => res(x)).catch(() => res(null));
            }).catch(() => {
                res(null);
            });
        }
        fs_1.default.readFile(uri, { encoding: "utf-8" }, (err, data) => {
            if (!data)
                return fs_1.default.readFile(path_1.default.join(__dirname, "..", uri), { encoding: "utf-8" }, (err, data) => {
                    if (data === null)
                        res(null);
                    try {
                        res(JSON.parse(data));
                    }
                    catch (ex) {
                        err && logger.error("error data", data);
                    }
                });
            res(JSON.parse(data));
        });
    });
}
exports.getData = getData;
