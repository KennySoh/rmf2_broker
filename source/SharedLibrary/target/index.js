"use strict";
/*export {ColumnBase, ColumnBoolean, ColumnComplex,ColumnDate,ColumnDefinition,ColumnDropdown,ColumnFile,
    ColumnFloat,ColumnInteger,ColumnMeta,ColumnOptions,ColumnString,ComplexArray,ComplexModel
  } from "./column_type"
export {initiate, warn, debug, development_debug, Logger, } from "./logger"
export {
    replaceAll,encrypt,decrypt, sequential, isGroupFilter, isDictionary, isElement,
    getDateTimeStr,getClassName, find, get_filter
} from "./utility"
export {serve_file, iController} from "./controller"

export {ExtError, OP, COMPARE_OPERATOR, all_status,SIMPLE_ELEMENT, SIMPLE_ELEMENT_LIST} from "./definition"*/
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __exportStar = (this && this.__exportStar) || function(m, exports) {
    for (var p in m) if (p !== "default" && !Object.prototype.hasOwnProperty.call(exports, p)) __createBinding(exports, m, p);
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.SYSTEM_CONSTANT = exports.setEnv = void 0;
const logger_1 = require("./logger");
const utility_1 = require("./utility");
const os_1 = require("os");
__exportStar(require("./column_type"), exports);
__exportStar(require("./logger"), exports);
//export * from "./controller"
__exportStar(require("./WebController"), exports);
__exportStar(require("./definition"), exports);
__exportStar(require("./utility"), exports);
__exportStar(require("./swaggerUtil"), exports);
__exportStar(require("./global"), exports);
__exportStar(require("./protection"), exports);
const logger = (0, logger_1.getLog)();
process.on('unhandledRejection', function (err, promise) {
    logger.error('Unhandled rejection (promise: ', promise, ', reason: ', err, ').');
});
function setEnv() {
    let pp = process.env;
    let ok = true;
    do {
        const qq = Object.entries(pp);
        ok = true;
        const oo = Object.entries(pp).reduce((x, y) => {
            qq.forEach((a, b) => {
                const m = !(0, utility_1.find)(y[1] || "", "${" + a[0] + "}");
                ok = ok && m;
                y[1] = (0, utility_1.replaceAll)(y[1] || "", "${" + a[0] + "}", a[1] || "");
            });
            if (y[1] !== undefined) {
                x[y[0]] = y[1];
                process.env[y[0]] = y[1];
            }
            return x;
        }, {});
        pp = oo;
    } while (!ok);
}
exports.setEnv = setEnv;
setEnv();
exports.SYSTEM_CONSTANT = {
    DB_SCHEMA: process.env.SCHEMA || "SYSTEM",
    DATABASE_CONNECTION: process.env.SYSTEM_DB || "",
    LOGGER_CONNECTION: process.env.LOGGING_DATABASE || "",
    STREAM_CONNECTION: process.env.SYSTEM_LISTEN || "",
    PUBLISH_CONNECTION: process.env.SYSTEM_PUBLISH || "",
    HOST: (0, os_1.hostname)(),
    SYSTEM_SECRET: "jsncwq8r3qcdsaj1XSW",
    LOGGER_EVENT: "@DATA_LOGGER@",
    SYSTEM_DB_NAME: "@SYSTEM@",
    SYSTEM_EVENT_NAME: "@SYSTEM@",
    APP_NAME: process.env.APP_NAME || "RMF_SERVICE",
    WEB_PORT: parseInt(process.env.PORT || "4299"),
    QUEUE_SIZE: {
        default: 1000
    },
    SYSTEM_EVENT: {
        SYSTEM_CONFIG_CHANGE: "@SYSTEM_CONFIG@", //Data model change
        SYSTEM_EVENT: "@SYSTEM@"
    }
};
