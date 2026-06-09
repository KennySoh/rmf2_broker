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
const webAppModule_1 = require("@rmf/webAppModule");
const express_1 = __importDefault(require("express"));
const eventmanager_1 = require("@rmf/eventmanager");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
require("@rmf/databasedriver");
const port = sharedlibrary_1.SYSTEM_CONSTANT.WEB_PORT;
const APP_NAME = sharedlibrary_1.SYSTEM_CONSTANT.APP_NAME;
(0, sharedlibrary_1.setEnv)();
function start() {
    return __awaiter(this, void 0, void 0, function* () {
        const web = (0, express_1.default)();
        const shut = yield (0, sharedlibrary_1.initiate)(APP_NAME, undefined, undefined, process.env.RMF_LOGGER_HOST);
        const logger = (0, sharedlibrary_1.getLog)();
        const local = (0, sharedlibrary_1.getLog)("local");
        const data = (type, id, topic, host, data, time, noCommit) => {
            //if(EventManagerModule.instance)EventManagerModule.instance.eventCallback(type,id,topic,host,data,time,noCommit);
        };
        const status = (type, id, data, time) => {
            local.debug("Status Change", type, id, data, time);
        };
        const app = yield webAppModule_1.WebApp.GetWebApp(sharedlibrary_1.SYSTEM_CONSTANT.DATABASE_CONNECTION, sharedlibrary_1.SYSTEM_CONSTANT.STREAM_CONNECTION, sharedlibrary_1.SYSTEM_CONSTANT.PUBLISH_CONNECTION, status, data, web);
        const se = yield app.getEventCallback();
        app.addWebModule((app) => {
            const x = eventmanager_1.EventManagerModule.create(app, {});
            return x;
        });
        yield app.run(port, () => {
            web.get("/", (a, b) => {
                b.redirect("/docs");
            });
            logger.debug(APP_NAME + " is running ", port);
            return Promise.resolve();
        });
    });
}
start().then(() => {
});
