"use strict";
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
var _a;
Object.defineProperty(exports, "__esModule", { value: true });
const webAppModule_1 = require("@rmf/webAppModule");
const express_1 = __importDefault(require("express"));
const data_loggers_1 = require("@rmf/data-loggers");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
require("@rmf/databasedriver");
const port = ((_a = process.env.PORT) === null || _a === void 0 ? void 0 : _a.length) ? parseInt(process.env.PORT) : 4000;
const data = (type, id, topic, host, data, time) => {
};
const status = (type, id, data, time) => {
};
const APP_NAME = "DatabaseConnector";
(0, sharedlibrary_1.setEnv)();
function start() {
    return __awaiter(this, void 0, void 0, function* () {
        yield (0, sharedlibrary_1.initiate)(APP_NAME, undefined, undefined, process.env.RMF_LOGGER_HOST);
        const local = (0, sharedlibrary_1.getLog)("local");
        const network = (0, sharedlibrary_1.getLog)();
        const web = (0, express_1.default)();
        try {
            const app = yield webAppModule_1.WebApp.GetWebApp(sharedlibrary_1.SYSTEM_CONSTANT.DATABASE_CONNECTION, sharedlibrary_1.SYSTEM_CONSTANT.STREAM_CONNECTION, sharedlibrary_1.SYSTEM_CONSTANT.PUBLISH_CONNECTION, status, data, web);
            const eventCallback = yield app.getEventCallback();
            app.addWebModule((app => data_loggers_1.DataLoggerModule.create(app, { conn: sharedlibrary_1.SYSTEM_CONSTANT.LOGGER_CONNECTION, table: null })));
            //app.addWebModule((app=>OrionV2.create(app,{ORION_ROOT:CONTEXT_BROKER},eventCallback||undefined)));
            //app.addWebController(true,(app=>new TableRoute(app,Model.DatabaseConnection)));
            yield app.run(port, () => {
                web.get("/", (a, b) => {
                    b.redirect("/docs");
                });
                network.debug(APP_NAME + " is running ", port);
                return Promise.resolve();
            });
        }
        catch (ex) {
            network.error(ex);
            return Promise.reject();
        }
    });
}
start().then(() => {
}).catch((err) => {
});
