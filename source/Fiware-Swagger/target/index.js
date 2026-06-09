"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.SwaggerModule = void 0;
const express_1 = __importDefault(require("express"));
const webAppModule_1 = require("@rmf/webAppModule");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const tcp_ping_1 = __importDefault(require("tcp-ping"));
const utility_1 = require("./utility");
const drivers_1 = require("@rmf/drivers");
const dns_1 = require("dns");
const logger = (0, sharedlibrary_1.getLog)();
const def = {
    "url": "{protocol}://{hostname}:{port}{sub}",
    "variables": {
        "protocol": {
            "enum": [
                "http",
                "https"
            ],
            "default": "http"
        },
        "hostname": {
            "default": "localhost"
        },
        "port": {
            "default": 80
        },
        "sub": {
            "default": ""
        },
    }
};
let STATUS = { time: new Date(), data: {} };
let running = false;
let _host = null;
function __getData() {
    if (_host)
        return Promise.resolve();
    _host = Object.entries(process.env).filter(x => x[0].startsWith("HOST")).reduce((ap, c) => {
        const ENV = Object.entries(process.env);
        const NP = ENV.filter(x => x[0].startsWith("PORT_" + c[0].toUpperCase().substring(5))).map(en => {
            const exp = ENV.filter(y => y[0] === (`EXPOSED_${en[0].toUpperCase().substring(5)}`))[0];
            const exp2 = (exp === null || exp === void 0 ? void 0 : exp[1]) ? ENV.filter(y => y[0] === (`WEB_${exp[0].toUpperCase().substring(8)}`))[0] : undefined;
            return [en[1], exp === null || exp === void 0 ? void 0 : exp[1], exp2 === null || exp2 === void 0 ? void 0 : exp2[1]];
        });
        if (c[1]) {
            ap[c[1]] = {
                ip: "",
                name: c[0].substring(5),
                port: NP.reduce((p, x) => {
                    if (x[0]) {
                        p.push({ port: parseInt((0, utility_1.replaceWithEnvVars)(x[0])), exposed: x[1] ? parseInt((0, utility_1.replaceWithEnvVars)(x[1])) : undefined, web: x[2] });
                    }
                    return p;
                }, [])
            };
        }
        return ap;
    }, {});
    return new Promise(res => {
        fs_1.default.readFile("./services.json", { encoding: "utf-8" }, (Err, data) => {
            var tempData = JSON.parse(data || "[]");
            data = (0, utility_1.replaceWithEnvVars)(data || "{}");
            Err && logger.error(Err);
            const temp = JSON.parse(data || "[]");
            _host = temp.reduce((x, y, i) => {
                const h = (0, utility_1.replaceWithEnvVars)(y.host);
                if (y.port.length === 0) {
                    var name = tempData[i];
                    if (name.host.startsWith("${HOST_") && name.host.endsWith("}")) {
                        var t = name.host.substring(7);
                        t = t.substring(0, t.length - 1);
                        y.port.push({
                            "exposed": "${EXPOSED_" + t + "}",
                            "actual": "${PORT_" + t + "}"
                        });
                    }
                }
                const a = {
                    host: h, name: (0, utility_1.replaceWithEnvVars)(y.name), desc: y.desc ? (0, utility_1.replaceWithEnvVars)(y.desc) : undefined,
                    port: y.port.map(a => {
                        var _a, _b;
                        const exist = (_host || {})[h];
                        const exp = a.exposed ? parseInt((0, utility_1.replaceWithEnvVars)(a.exposed)) : undefined;
                        const web = ((_a = a.exposed) === null || _a === void 0 ? void 0 : _a.length) ? (_b = ((exist === null || exist === void 0 ? void 0 : exist.port) || []).filter(ae => ae.exposed === exp)[0]) === null || _b === void 0 ? void 0 : _b.web : undefined;
                        return {
                            exposed: exp, port: parseInt((0, utility_1.replaceWithEnvVars)(a.actual)), web
                        };
                    })
                };
                x[a.host] = { desc: a.desc, port: a.port, name: a.name, ip: "" };
                return x;
            }, _host || {});
            var k = Object.entries(_host).map(u => new Promise(rr => {
                (0, dns_1.lookup)(u[0], (ee, o) => {
                    u[1].ip = o;
                    rr([u[0], u[1]]);
                });
            }));
            Promise.all(k).then(xx => {
                _host = xx.reduce((m, n) => {
                    m[n[0]] = n[1];
                    return m;
                }, {});
                res();
            });
        });
    });
}
function UpdateStatus() {
    return new Promise(res => {
        __getData().finally(() => {
            Promise.all(Object.entries(_host || {}).map(e => new Promise(res => {
                if (e[1].port.length) {
                    tcp_ping_1.default.probe(e[1].ip, e[1].port[0].port, (err, f) => {
                        console.log("PROBE", e[0], e[1].ip, e[1].port[0].port, err, f);
                        return res({ host: e[0], status: !err && f });
                    });
                }
                else {
                    tcp_ping_1.default.ping({ address: e[1].ip, timeout: 1000 }, (err, data) => {
                        console.log("PING", e[0], e[1].ip, err, JSON.stringify(data.results[0]));
                        return res({ host: e[0], status: !err && !data.results[0].err });
                    });
                }
            }))).then(st => {
                STATUS.time = new Date();
                STATUS.data = Object.entries(_host || {}).reduce((p, c) => {
                    p[c[0]] = { name: c[1].name, desc: c[1].desc, status: false, port: c[1].port };
                    return p;
                }, STATUS.data);
                st.forEach(a => {
                    if (STATUS.data[a.host])
                        STATUS.data[a.host].status = a.status;
                    ;
                });
                res(STATUS);
                webAppModule_1.StreamingEvent.emit("@STATUS");
            });
        });
    });
}
class SwaggerModule extends webAppModule_1.WebModule {
    shutdown() {
        clearInterval(this.timer);
        return Promise.resolve();
    }
    get name() { return "swagger"; }
    setupSystemDatabase(conn) {
        webAppModule_1.StreamingEvent.addListener(this.config.channel, (msg) => {
            this.webBroadcast({ type: "app_log", msg: JSON.parse(msg) });
        });
        return new Promise((res1, rej) => {
            res1();
        });
    }
    dataCallback(type, id, topic, host, data, timeStamp, noCommit) {
        logger.debug("RECEIVE IN MODULE", type, id, topic, host, data, timeStamp);
        webAppModule_1.StreamingEvent.emit("@EVENT", JSON.stringify({ type, id, data, timeStamp, topic, host }));
    }
    setupWebRoute(app) {
        return new Promise(res => {
            fs_1.default.readFile(path_1.default.resolve(__dirname, "..", "swagger_list.json"), { encoding: "utf-8" }, (Err, data) => {
                var _a;
                Err && logger.error(Err);
                const js = (0, utility_1.fix)(JSON.parse((data)));
                try {
                    const name = `@${this.config.channel || "APP_LOG"}`;
                    this.logDatabase = (_a = Object.values(drivers_1.TableDataDB.all_instances[name] || {}).filter(x => x.schema === this.config.schema && x.table === this.config.table)) === null || _a === void 0 ? void 0 : _a[0];
                    logger.debug("setting up logger database entity");
                }
                catch (ex) {
                }
                Promise.all(Object.entries(js).map(v => new Promise(res => {
                    if (v[1].source.startsWith(".")) {
                        v[1].source = path_1.default.resolve(__dirname, "..", v[1].source);
                    }
                    (0, utility_1.getData)(v[1].source).then(x => {
                        if (x === null)
                            return res(null);
                        if (v[1].external) {
                            v[1].external.url = (0, utility_1.replaceWithEnvVars)(v[1].external.url);
                        }
                        if (v[1].internal) {
                            v[1].internal.url = (0, utility_1.replaceWithEnvVars)(v[1].internal.url);
                        }
                        const x1 = v[1].test ? [{ url: v[1].test.url }, def] : [def];
                        x.servers = (0, utility_1.updateSwagger)(v[1].external, v[1].internal, ...x1);
                        /*app.use(`/doc/${v[0]}`,  swaggerUi.serveFiles(x),swaggerUi.serve, swaggerUi.setup(x, {
                          customCss:`
                            .swagger-ui .topbar , .swagger-ui > div:first-child , .swagger-ui .information-container.wrapper{  display:none;}`
                          
                        }))*/
                        app.get(`/swagger/${v[0]}.json`, (req, resp) => {
                            resp.send(x);
                        });
                        res([v[0], v[1], x.info, v[1].alias || x.info.title]);
                    });
                }))).then((data) => {
                    app.get("/status", (req, resp) => {
                        if (running) {
                            function cb() {
                                resp.send(STATUS);
                                webAppModule_1.StreamingEvent.removeListener("@STATUS", cb);
                            }
                            webAppModule_1.StreamingEvent.addListener("@STATUS", cb);
                        }
                        else {
                            running = true;
                            UpdateStatus().then(s => {
                                running = false;
                                resp.send(s);
                            });
                        }
                    });
                    app.get("/", (Req, resp) => {
                        resp.sendFile(path_1.default.join(__dirname, '../public/static/index.html'));
                    });
                    app.get("/folder", (req, resp) => {
                        resp.send(data.filter(x => x));
                    });
                    app.get("/event/:channel?", (req, response) => {
                        var _a, _b;
                        const cr = [];
                        if ((_a = req.params.channel) === null || _a === void 0 ? void 0 : _a.length) {
                            cr.push({ key: "categoryName", doc: { key: "$eq", doc: req.params.channel } });
                        }
                        if ((_b = req.query.level) === null || _b === void 0 ? void 0 : _b.length) {
                            cr.push({ key: "categoryName", doc: { key: "$eq", doc: req.query.level } });
                        }
                        let xr = undefined;
                        if (cr.length) {
                            if (cr.length === 1) {
                                xr = cr[0];
                            }
                            else {
                                xr = { key: "$and", doc: cr };
                            }
                        }
                        if (this.logDatabase) {
                            let cnt = req.query.count ? parseInt(req.query.count) : 50;
                            if (cnt < 1 || isNaN(cnt))
                                cnt = 50;
                            this.logDatabase.read({ order: { field: "startTime", ascending: false }, pagination: { current_page: 0, page_size: cnt }, criteria: xr }).then(d => {
                                response.send((d.data || []).reverse());
                            }).catch((ex) => {
                                logger.error(ex);
                                response.status(500).send("unable to process");
                            });
                        }
                        else {
                            response.status(404).send({ err: "no data" });
                        }
                        /*
                        
                                              (MemoryCache.instance?MemoryCache.instance.getLog(`${req.params.channel.toUpperCase()}`):Promise.resolve<string[]>([])).then(x=>{
                                                const headers = {
                                                  'Content-Type': 'text/event-stream',
                                                  'Connection': 'keep-alive',
                                                  'Cache-Control': 'no-cache'
                                                };
                                                response.writeHead(200, headers);
                                                x.reverse().forEach(data=>{
                                                  response.write(`data: ${data}\n\n`);
                                                });
                                                function listenerCb(data:string){
                                                  response.write(`data: ${data}\n\n`);
                                                }
                                                StreamingEvent.addListener(key,listenerCb);
                                                req.on('close', () => {
                                                  StreamingEvent.removeListener(key,listenerCb);
                                                });
                                              })*/
                    });
                    app.use(express_1.default.static(path_1.default.join(__dirname, "../public/static")));
                    app.use((req, resp) => {
                        resp.redirect("/");
                    });
                    res();
                });
            });
        });
    }
    _setup() {
        return Promise.resolve();
    }
    constructor(app, config) {
        super(app, config);
        UpdateStatus().finally(() => {
            this.timer = setInterval(() => {
                if (running)
                    return;
                running = true;
                UpdateStatus().then(x => {
                    running = false;
                });
            }, 1000 * 10);
        });
    }
    static create(app, config) {
        UpdateStatus();
        return new SwaggerModule(app, {
            channel: config.event || "@APP_LOG",
            connect: config.connect || process.env.LOGGER_DATABASE || "",
            schema: config.schema || "",
            table: config.table || ""
        });
    }
}
exports.SwaggerModule = SwaggerModule;
