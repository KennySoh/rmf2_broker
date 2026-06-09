"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.initiate = exports.getLog = exports.development_debug = exports.fatal = exports.error = exports.warn = exports.info = exports.debug = exports.trace = exports.REDIS_LOG_CHANNEL = exports.loggers = void 0;
const log4js_1 = require("log4js");
const _1 = require(".");
const os_1 = __importDefault(require("os"));
const log4js_2 = require("log4js");
exports.loggers = undefined;
let consoleAlways = false;
exports.REDIS_LOG_CHANNEL = "@APP_LOG";
var COLOR_MAP;
(function (COLOR_MAP) {
    COLOR_MAP["trace"] = "37m";
    COLOR_MAP["debug"] = "32m";
    COLOR_MAP["info"] = "36m";
    COLOR_MAP["warn"] = "33m";
    COLOR_MAP["error"] = "31m";
    COLOR_MAP["fatal"] = "35m";
})(COLOR_MAP || (COLOR_MAP = {}));
function _log(color, logger, level, message, ...value) {
    if (logger && level && logger[level]) {
        logger[level](message, value);
        if (!consoleAlways)
            return;
    }
    var temp = message + " " + value.join(" ");
    process.stdout.write([color, temp, '\x1b[0m'].join("") + "\n");
}
function trace(message, ...value) {
    _log(`\x1b[${COLOR_MAP["trace"]}`, exports.loggers, "trace", message, ...value);
}
exports.trace = trace;
function debug(message, ...value) {
    _log(`\x1b[${COLOR_MAP["debug"]}`, exports.loggers, "debug", message, ...value);
}
exports.debug = debug;
function info(message, ...value) {
    _log(`\x1b[${COLOR_MAP["info"]}`, exports.loggers, "info", message, ...value);
}
exports.info = info;
function warn(message, ...value) {
    _log(`\x1b[${COLOR_MAP["warn"]}`, exports.loggers, "warn", message, ...value);
}
exports.warn = warn;
function error(message, ...value) {
    _log(`\x1b[${COLOR_MAP["error"]}`, exports.loggers, "error", message, ...value);
}
exports.error = error;
function fatal(message, ...value) {
    _log(`\x1b[${COLOR_MAP["fatal"]}`, exports.loggers, "fatal", message, ...value);
}
exports.fatal = fatal;
function development_debug(message, ...value) {
    _log(`\x1b[${COLOR_MAP["fatal"]}`, exports.loggers, "fatal", message, ...value);
}
exports.development_debug = development_debug;
var applicationId = process.env.APP_NAME;
var run = false;
var isClient = true;
function getLog(id) {
    const y = (isClient && (!id || id === 'default')) ? process.env.APP_NAME || applicationId : (id || "default");
    return (0, log4js_1.getLogger)(y);
}
exports.getLog = getLog;
const host = os_1.default.hostname();
function initiate(_applicationId, filename, level, mainLog) {
    if (run)
        return Promise.resolve(log4js_2.shutdown);
    run = true;
    (0, _1.setEnv)();
    applicationId = _applicationId || "";
    isClient = typeof mainLog === "string";
    return new Promise(res => {
        (0, log4js_1.addLayout)('json', function (config) {
            return function (logEvent) {
                const u = JSON.stringify(Object.assign({}, logEvent));
                return u;
            };
        });
        const appenders = typeof mainLog === "string" ? ["local", "network"] : ["default"];
        if (filename || typeof mainLog !== "string")
            appenders.push("file");
        const ap = (typeof mainLog === "string" || mainLog === undefined || mainLog.appender === undefined) ? {} : { type: mainLog.appender.type, connect: mainLog.connect, schema: mainLog.schema, table: mainLog.table, event: mainLog.event };
        let cfg = {
            appenders: {
                local: { type: "console", layout: { type: "coloured" } },
                default: (typeof mainLog === "string" || mainLog === undefined) ? { type: "console" } : Object.assign(ap || {}),
                network: isClient ? { type: "tcp", host: mainLog } : { type: "tcp-server", host: "0.0.0.0" }
            },
            categories: {
                [applicationId || ""]: { appenders: appenders, level: "ALL", },
                default: { appenders: appenders, level: "ALL", },
                local: { appenders: ["local"], level: "ALL", }
            }
        };
        if (filename || typeof mainLog !== "string") {
            filename = filename || "/home/node/application.log";
            console.log("SETTING LOG", filename);
            const f = typeof filename === "string" ? {
                maxLogSize: 1024 * 1024 * 3,
                backups: 3,
                compress: false,
                fileName: filename.startsWith("@") ? filename.substring(1) : filename,
                consoleAlways: filename.startsWith("@")
            } : filename;
            cfg.appenders["file"] = { type: 'file', layout: { type: "basic" }, filename: f.fileName, maxLogSize: f.maxLogSize, backups: f.backups, compress: f.compress };
        }
        if (mainLog)
            console.info("Application log will be sent to ", mainLog);
        try {
            (0, log4js_1.configure)(cfg);
        }
        catch (ex) {
            console.error(ex);
        }
        exports.loggers = getLog();
        return res(log4js_2.shutdown);
    });
}
exports.initiate = initiate;
