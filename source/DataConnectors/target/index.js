"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.seed = seed;
const drivers_1 = require("@rmf/drivers");
const webAppModule_1 = require("@rmf/webAppModule");
const entities_1 = __importDefault(require("./entities"));
const routes_1 = __importDefault(require("./routes"));
const system_1 = require("./entities/system");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const appLog = (0, sharedlibrary_1.getLog)();
class DataConnectModule extends webAppModule_1.WebModule {
    shutdown() {
        if (this.route)
            return this.route.shutdown();
        return Promise.resolve();
    }
    get name() { return "database"; }
    constructor(app) {
        super(app, {});
        (0, entities_1.default)((type, id, data, timestamp, topic) => app.sendEvent(type, id, data, timestamp, topic));
    }
    setupSystemDatabase(conn) {
        return new Promise((res1, rej) => {
            conn.read(system_1.DatabaseConnection.instance, { criteria: { key: "active", doc: { key: "$eq", doc: 1 } } }).then(dbCon => {
                appLog.info("DB MODEL 01");
                (dbCon.count === 0 ? Promise.resolve() : Promise.all(dbCon.data.map(e => new Promise(res => {
                    const dr = drivers_1.DbDriver.drivers[e.type];
                    if (!dr) {
                        appLog.error(`<${e.type}> from <${e.id}> is not defined`);
                        return res();
                    }
                    const cfg = (0, drivers_1.getData)(dr.config(), e.config);
                    dr.create(e.id, cfg).then(() => {
                        appLog.log(`<${e._id}> connection is registered`);
                    }).catch((err) => {
                        appLog.error("Unable to get database connection module " + e.id);
                    }).finally(() => {
                        res();
                    });
                })))).then(() => res1()).catch(rej);
            });
        });
    }
    setupWebRoute(app) {
        return new Promise(res => {
            this.route = new routes_1.default(app);
            res();
        });
    }
    _setup() {
        return Promise.resolve();
    }
    static create(app, config) {
        return new DataConnectModule(app);
    }
}
exports.default = DataConnectModule;
function seed(b = () => { }) {
    (0, entities_1.default)(b);
}
