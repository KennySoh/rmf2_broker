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
Object.defineProperty(exports, "__esModule", { value: true });
require("@rmf/databasedriver");
const webAppModule_1 = require("@rmf/webAppModule");
const express_1 = __importDefault(require("express"));
const broker_swagger_1 = require("@rmf/broker-swagger");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const port = parseInt(process.env.PORT || "4200");
const APP_NAME = "DeveloperConsole";
(0, sharedlibrary_1.setEnv)();
function start() {
    return __awaiter(this, void 0, void 0, function* () {
        const web = (0, express_1.default)();
        const LOG = {
            connect: process.env.APP_LOG_DATABASE || "",
            schema: "",
            table: "rmf_app_log",
            appender: webAppModule_1.myAppenderModule,
            event: "@APP_LOG@"
        };
        yield (0, sharedlibrary_1.initiate)(APP_NAME, undefined, undefined, LOG);
        const logger = (0, sharedlibrary_1.getLog)();
        const local = (0, sharedlibrary_1.getLog)("local");
        const data = (type, id, topic, host, data, time) => {
        };
        const status = (type, id, data, time) => {
            local.debug("NEW STATUS", type, id, data, time);
        };
        const app = yield webAppModule_1.WebApp.GetWebApp(sharedlibrary_1.SYSTEM_CONSTANT.DATABASE_CONNECTION, sharedlibrary_1.SYSTEM_CONSTANT.STREAM_CONNECTION, sharedlibrary_1.SYSTEM_CONSTANT.PUBLISH_CONNECTION, status, data, web);
        yield app.getEventCallback();
        app.addWebModule((app) => broker_swagger_1.SwaggerModule.create(app, LOG));
        yield app.run(port, () => {
            logger.debug(APP_NAME + " is running ", port);
            return Promise.resolve();
        });
    });
}
start().then(() => {
});
