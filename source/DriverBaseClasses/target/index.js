"use strict";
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
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.StreamerEvent = exports.PublishInstance = exports.EventInstance = exports.PollingInstance = exports.Streamer = exports.PublishDriverFactory = exports.StreamDriverFactory = exports.DbTransact = exports.NumberSequence = exports.ParamSequence = exports.parseStatement = exports.tableCurdRoute = exports.CustomTable = exports.SystemDataTable = exports.TableDataDB = exports.DbDriver = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const events_1 = __importDefault(require("events"));
const connection_1 = require("./streamer/connection");
__exportStar(require("./database/data_connection"), exports);
var data_driver_1 = require("./database/data_driver");
Object.defineProperty(exports, "DbDriver", { enumerable: true, get: function () { return data_driver_1.DbDriver; } });
var data_table_1 = require("./database/data_table");
Object.defineProperty(exports, "TableDataDB", { enumerable: true, get: function () { return data_table_1.TableDataDB; } });
Object.defineProperty(exports, "SystemDataTable", { enumerable: true, get: function () { return data_table_1.SystemDataTable; } });
Object.defineProperty(exports, "CustomTable", { enumerable: true, get: function () { return data_table_1.CustomTable; } });
__exportStar(require("./utility"), exports);
var webController_1 = require("./database/webController");
Object.defineProperty(exports, "tableCurdRoute", { enumerable: true, get: function () { return webController_1.tableCurdRoute; } });
var utility_1 = require("./database/utility");
Object.defineProperty(exports, "parseStatement", { enumerable: true, get: function () { return utility_1.parseStatement; } });
Object.defineProperty(exports, "ParamSequence", { enumerable: true, get: function () { return utility_1.ParamSequence; } });
Object.defineProperty(exports, "NumberSequence", { enumerable: true, get: function () { return utility_1.NumberSequence; } });
Object.defineProperty(exports, "DbTransact", { enumerable: true, get: function () { return utility_1.DbTransact; } });
var driver_1 = require("./streamer/driver");
Object.defineProperty(exports, "StreamDriverFactory", { enumerable: true, get: function () { return driver_1.StreamDriverFactory; } });
var driver_2 = require("./publisher/driver");
Object.defineProperty(exports, "PublishDriverFactory", { enumerable: true, get: function () { return driver_2.PublishDriverFactory; } });
var connection_2 = require("./streamer/connection");
Object.defineProperty(exports, "Streamer", { enumerable: true, get: function () { return connection_2.Streamer; } });
var publisher_1 = require("./publisher/publisher");
Object.defineProperty(exports, "PollingInstance", { enumerable: true, get: function () { return publisher_1.PollingInstance; } });
Object.defineProperty(exports, "EventInstance", { enumerable: true, get: function () { return publisher_1.EventInstance; } });
Object.defineProperty(exports, "PublishInstance", { enumerable: true, get: function () { return publisher_1.PublishInstance; } });
const Handler = {};
const logger = (0, sharedlibrary_1.getLog)();
exports.StreamerEvent = new events_1.default.EventEmitter();
exports.StreamerEvent.addListener("error", (id) => {
    if (Handler[id])
        return;
    Handler[id] = setInterval(() => {
        connection_1.Streamer.instance[id] && connection_1.Streamer.instance[id].reset().then((ok) => {
            if (ok && Handler[id]) {
                clearInterval(Handler[id]);
                delete Handler[id];
            }
        }).catch(ex => {
            logger.error(ex, "retrying in 10s");
        });
    }, 10000);
});
exports.StreamerEvent.addListener("close", (id) => {
    Handler[id] && clearInterval(Handler[id]);
    delete Handler[id];
});
