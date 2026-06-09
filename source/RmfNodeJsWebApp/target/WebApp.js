"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.WebApp = void 0;
const http_1 = __importDefault(require("http"));
const express_1 = __importDefault(require("express"));
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const database_1 = require("./utility/database");
const log4js_1 = __importDefault(require("log4js"));
const cors_1 = __importDefault(require("cors"));
const socket_io_1 = require("socket.io");
const drivers_1 = require("@rmf/drivers");
const js_yaml_1 = require("js-yaml");
const eventdriver_1 = require("@rmf/eventdriver");
const drivers_2 = require("@rmf/drivers");
const SYSTEM_DB_NAME = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_DB_NAME;
//const sysEventName = process.env.SYSTEM_EVENT_NAME?process.env.SYSTEM_EVENT_NAME : "@SYSTEM@";
//const sysConfigEventName = ["@CONFIG_EVENT@","@RECEIVE@"];
const PORT = parseInt(process.env.PORT || "4001");
const cache = {
    data: {},
    status: {}
};
function getCache() {
    return cache;
}
class WebApp {
    get connection() { return this.__connection; }
    set connection(v) { this.__connection = v; }
    get id() { return `${this.name}-${sharedlibrary_1.SYSTEM_CONSTANT.HOST}`; }
    ;
    constructor(name, db, app) {
        this.modules = [];
        this.publisher = {};
        this.initEvent = [];
        this.initWebRoute = { protect: [], unprotect: [] };
        this.controller = [];
        this.protection = {};
        this.__protect = {};
        this.temp = [];
        this.name = name;
        this.app = app || (0, express_1.default)();
        this.driver = db.driver;
        this.dbConfig = db.config;
        this.server = http_1.default.createServer(this.app);
        this.io = new socket_io_1.Server(this.server);
        WebApp.instance = this;
        this.logger = { network: (0, sharedlibrary_1.getLog)(), local: (0, sharedlibrary_1.getLog)("local") };
    }
    get SysConnName() { return SYSTEM_DB_NAME; }
    getConnection(conn, check) {
        return new Promise((res, rej) => {
            conn.connect().then((q) => {
                if (check) {
                    q.close().finally(() => {
                        q ? res(conn) : rej("unable to connect system database");
                    });
                }
                else {
                    if (q) {
                        res(q);
                    }
                    else {
                        rej("unable to connect system database");
                    }
                }
            }).catch(ex => {
                rej(ex);
            });
        });
    }
    SysConnection(check) {
        if (this.connection)
            return this.getConnection(this.connection, !!check);
        return new Promise((res, rej) => {
            const db = drivers_1.DbDriver.drivers[this.driver];
            if (!db) {
                this.logger.network.error("System DB connection driver not found");
                return rej("System DB failed");
            }
            db.create(sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_DB_NAME, this.dbConfig).then(e => {
                if (!e)
                    return rej("System DB connection error");
                this.connection = e;
                res(this.getConnection(e, !!check));
            });
        });
    }
    addProtection(label, create) {
        this.__protect[label] = create;
    }
    addWebModule(callback) {
        callback(this);
    }
    sendEvent(type, id, data, timestamp, topic) {
        const u = this.publisher[type] || this.publisher[sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT_NAME];
        if (u) {
            const ee = u;
            this.temp.splice(0, this.temp.length).forEach(a => {
                ee(a.type, a.id, a.data, a.timestamp, a.topic);
            });
            u(type, id, data, timestamp, topic);
        }
        else {
            if (this.temp.length < sharedlibrary_1.SYSTEM_CONSTANT.QUEUE_SIZE.default) {
                this.temp.push({ type, id, data, timestamp, topic });
            }
        }
    }
    ;
    setPublisher(driver, name, config) {
        const p = drivers_2.PublishDriverFactory.driver[driver];
        return new Promise(Res => {
            if (!p)
                return Res();
            p.create(name, config).connect(true).then(dx => {
                const br = (a, b, c, d, e) => dx.update_data(a, b, c, d, e);
                this.publisher[name] = br;
                Res();
            }).catch(() => Res());
        });
    }
    getEventCallback(...publisher) {
        return new Promise((res, rej) => {
            const qq = publisher.filter(x => !drivers_2.PublishDriverFactory.instances[x.name]);
            (0, sharedlibrary_1.sequential)(...qq.map(e => () => new Promise(res => {
                return this.setPublisher(e.driver, e.name, e.config).finally(res);
            }))).then(a => {
                res(this.sendEvent.bind(this));
            });
        });
    }
    getListener(...streamer) {
        return new Promise((res, rej) => {
            const qq = streamer.filter(x => !drivers_1.Streamer.instance[x.name] && drivers_1.StreamDriverFactory.driver[x.driver]);
            (0, sharedlibrary_1.sequential)(...qq.map(e => () => new Promise((res, rej) => {
                drivers_1.StreamDriverFactory.driver[e.driver].connect(e.name, e.config).then(c => {
                    c.subscribe().then((s) => {
                        res();
                    }).catch(() => {
                        c.close("").finally(() => {
                            rej();
                        });
                    });
                });
            }))).then(a => {
                res();
            }).catch(rej);
        });
    }
    addInitiate(event) {
        this.initEvent.push(event.bind(this));
    }
    addWebRoute(event, protect) {
        (protect ? this.initWebRoute.protect : this.initWebRoute.unprotect).push(event.bind(this));
    }
    addWebController(protect, controller, ...args) {
        (protect ? this.initWebRoute.protect : this.initWebRoute.unprotect).push((app) => new Promise(res => {
            this.controller.push(controller(app, ...args));
            res();
        }));
    }
    run(port, callback) {
        return new Promise((res, rej) => {
            this.sendEvent("status", this.id, { status: "created" }, new Date(), null);
            this._run(port, callback).then(() => {
                this.sendEvent("status", this.id, { status: "connected" }, new Date(), null);
                res(this);
            }).catch(ex => {
                this.sendEvent("status", this.id, { status: "error" }, new Date(), null);
                rej(ex);
            });
        });
    }
    websSocketIo(name, msg, type) {
        if (name !== "swagger") {
            this.logger.network.info("--emitting", `-c-${name}`, msg);
        }
        console.log(name, msg);
        this.io.emit(`-c-${name}`, msg);
        if (type) {
            this.io.emit(`-c-${name}:${type}`, msg);
            this.io.emit(`-t-${type}`, msg);
        }
    }
    dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
        this.modules.forEach(x => {
            x.dataCallback(type, id, topic, host, data, timeStamp, noCommit);
        });
    }
    statusCallback(type, id, status, timestamp) {
        this.modules.forEach(x => {
            x.statusCallback(type, id, status, timestamp);
        });
    }
    _run(port, callback) {
        const _PORT = port || PORT;
        const app = this.app;
        app.use(express_1.default.json());
        app.use(express_1.default.urlencoded());
        app.use((0, cors_1.default)());
        app.get("/:model/context.jsonld", (web, resp) => {
            fetch(`http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/context/model/${encodeURIComponent(`${web.params.model}`)}?sys=true&yaml=true`).then(data => {
                data.text().then(k => {
                    var _a;
                    try {
                        const js = (0, js_yaml_1.load)(k);
                        const schema = ((_a = ((Object.values(js)[0] || {}))) === null || _a === void 0 ? void 0 : _a.properties) || {};
                        const aay = Object.entries(schema).reduce((p, _c) => {
                            var _a;
                            const c = _c;
                            switch (`${((_a = c[1]) === null || _a === void 0 ? void 0 : _a.type) || ""}`) {
                                case "string": {
                                    if (c[1].format === "date-time ") {
                                        p[c[0]] = "https://schema.org/DateTime";
                                    }
                                    else {
                                        p[c[0]] = "https://schema.org/Text";
                                    }
                                    return p;
                                }
                                case "number": {
                                    p[c[0]] = "https://schema.org/Number";
                                    break;
                                }
                                case "boolean": {
                                    p[c[0]] = "https://schema.org/Boolean";
                                    break;
                                }
                                default:
                                    p[c[0]] = "https://schema.org/Text";
                            }
                            return p;
                        }, {});
                        resp.send({ "@context": aay });
                    }
                    catch (Ex) {
                        resp.send({ "@context": [] });
                    }
                });
            }).catch(ex => {
                resp.send({ "@context": [] });
            });
        });
        const mgr = new sharedlibrary_1.SwaggerManager();
        return new Promise((res, rej) => {
            this.SysConnection().then((conn) => {
                this.logger.network.debug("system database connection setup");
                (0, sharedlibrary_1.sequential)(...Object.entries(this.__protect).map(x => () => new Promise(res => {
                    x[1]().then(a => {
                        this.protection[x[0]] = a;
                        res();
                    });
                })), ...this.modules.map(x => {
                    return () => new Promise(res => {
                        if (x.websocketReceive) {
                            const y = x.websocketReceive.bind(x);
                            this.io.on(`-s-${x.name}`, (msg) => {
                                y(msg);
                            });
                        }
                        x.setup().finally(() => {
                            res();
                        });
                    });
                }), ...this.initWebRoute.unprotect.map(x => {
                    return () => x(app);
                }), ...this.initEvent.map(x => {
                    return () => x(conn);
                })).then(() => {
                    this.logger.network.debug("web route created successfully");
                    conn.close("FLAG").finally(() => {
                        const vpc = Object.entries(this.protection);
                        if (vpc.length && this.initWebRoute.protect.length) {
                            app.use((req, resp, next) => {
                                vpc.reduce((p, c) => new Promise((res, rej) => {
                                    p.then(ok => {
                                        if (ok)
                                            return res(ok);
                                        c[1].protect(req, resp, next).then(v => {
                                            v.name = c[0];
                                            res(v);
                                        }).catch(ex => {
                                            res(null);
                                        });
                                    }, rej);
                                }), Promise.resolve(null)).then(x => {
                                    resp.locals.auth = x;
                                    next();
                                }).catch(err => {
                                    resp.status(403).send("Authorization unknown error");
                                });
                            });
                        }
                        (0, sharedlibrary_1.sequential)(...this.initWebRoute.protect.map(x => {
                            return () => x(app);
                        })).finally(() => {
                            Object.entries(sharedlibrary_1.WebController.allEndPoint).forEach(x => {
                                mgr.addEndPoint(x[0], ...x[1]);
                            });
                            this.logger.local.debug("preparing swagger configuration");
                            const sw = sharedlibrary_1.WebController.serveSwagger(mgr, this.app._router, "/docs", {
                                info: {
                                    title: `Swagger file for RMF`, description: `Swagger file for ${this.name} `
                                }
                            });
                            app.get("/swaggrer.json", (req, resp) => {
                                resp.send(sw);
                            });
                            /*createSwagger(process.env.OIDC_URL||"https://localhost:43398",  sw,[]).then((swagger:any)=>{
                                app.use("/docs",swaggerUi.serve,(a:express.Request,b:express.Response,c:NextFunction)=>{
                                    const sw1 = getSwagger();
                                    c();
                                }, swaggerUi.setup(getSwagger()));
                                app.use("/",(req,resp)=>resp.redirect("/docs"));
                            */
                            (callback ? callback() : Promise.resolve()).finally(() => {
                                app.use((r, q, n) => {
                                    q.status(404).send("not found");
                                });
                                this.server.listen(_PORT, () => {
                                    res(this);
                                });
                            });
                        });
                    }).catch(ex => {
                        this.logger.network.error(ex);
                    });
                }).catch((ex) => {
                    this.logger.network.error("Web App Error", ex);
                    conn.close().finally(() => {
                        rej();
                    });
                });
            });
        });
    }
    static GetWebApp(dbStr, stream, publish, statusCb, datacallback, app, name) {
        return new Promise((res, rej) => {
            (0, sharedlibrary_1.setEnv)();
            const logger = (0, sharedlibrary_1.getLog)();
            const conn = (0, database_1.getConnectionConfig)(dbStr);
            conn || logger.error("Error parsing DB ", dbStr);
            if (conn === null) {
                logger.error("Unable to connect system DB");
                return rej();
            }
            const wb = new WebApp(name || process.env.APP_NAME || "web_app", conn);
            function _dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
                wb.dataCallback(type, id, topic, host, data, timeStamp, noCommit);
                if (datacallback)
                    datacallback(type, id, topic, host, data, timeStamp, noCommit);
            }
            function _statusCallback(type, id, status, timestamp) {
                wb.statusCallback(type, id, status, timestamp);
                if (statusCb)
                    statusCb(type, id, status, timestamp);
            }
            (0, eventdriver_1.initiate)(_dataCallback, _statusCallback, getCache).finally(() => {
                const stm = (0, database_1.getStreamConfig)(stream);
                const pub = (0, database_1.getPublishConfig)(publish);
                stm || logger.error("Error parsing streamer ", stream);
                pub || logger.error("Error parsing publisher ", publish);
                if (conn === null || stm === null || pub === null)
                    return rej("system db failed");
                stm.name = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT_NAME;
                pub.name = sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_EVENT_NAME;
                wb.getEventCallback(pub).then((br) => {
                    wb.getListener(stm).then(() => {
                        logger.info("Streamer instance set up ", Object.keys(drivers_1.Streamer.instance));
                        logger.info("Publisher instance set up ", Object.keys(drivers_2.PublishDriverFactory.instances));
                        res(wb);
                    });
                });
            }).catch((ex) => {
                logger.error("System DB connection error", ex);
                rej(ex);
            });
        });
    }
    shutdown() {
        return Promise.all(this.modules.map(c => c.shutdown())).finally(() => {
            log4js_1.default.shutdown(() => {
                console.log("APPLICATION CLOSED");
            });
            drivers_1.StreamerEvent.removeAllListeners();
        });
    }
}
exports.WebApp = WebApp;
process.on("SIGTERM", () => {
    WebApp.instance.shutdown();
});
