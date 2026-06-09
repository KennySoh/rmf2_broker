"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
const fs_1 = __importDefault(require("fs"));
const dns_1 = require("dns");
const tcp_ping_1 = require("tcp-ping");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const worker_threads_1 = require("worker_threads");
const CACHE = {};
(0, sharedlibrary_1.setEnv)();
function replaceWithEnvVars(text) {
    return text.replace(/\$\{(\w+)\}/g, (match, variable) => {
        return process.env[variable] || match;
    });
}
function init() {
    return new Promise(res => {
        new Promise(Res => {
            fs_1.default.readFile("./services.json", { encoding: "utf-8" }, (err, data) => {
                var orig = JSON.parse(data || "{}");
                var processed = JSON.parse(replaceWithEnvVars(data || "{}"));
                processed = processed.map((p, i) => {
                    if (p.port.length === 0) {
                        var cur = orig[i];
                        if (cur.host.startsWith("${HOST_") && cur.host.endsWith("}")) {
                            var key = cur.host.substring(7);
                            key = key.substring(0, key.length - 1);
                            var exp = process.env["EXPOSED_" + key];
                            var len = process.env["PORT_" + key];
                            if ((exp === null || exp === void 0 ? void 0 : exp.length) || (len === null || len === void 0 ? void 0 : len.length)) {
                                p.port.push({ exposed: exp || "", actual: len || "" });
                            }
                        }
                    }
                    return p;
                });
                Res(processed);
            });
        }).then(out => {
            Promise.all(out.map(k => new Promise(rr => {
                (0, dns_1.resolve)(k.host, (err, add) => {
                    k.ip = (add === null || add === void 0 ? void 0 : add.length) ? add[0] : "";
                    rr(k);
                });
            }))).then(k => {
                console.log(JSON.stringify(k, undefined, "  "));
                res(k);
            });
        });
    });
}
init().then(d => {
    d.reduce((p, c) => {
        p[c.name] = { status: { name: c.name, ip: c.ip, host: c.host, status: "created", port: c.port.map(a => ({ exposed: parseInt(a.exposed), port: parseInt(a.actual) })) }, expiry: 0 };
        if (c.port.length) {
            (0, tcp_ping_1.probe)(c.ip, parseInt(c.port[0].actual), (err, e) => {
                const ok = !err && e;
                const dt = new Date().getTime();
                console.log("PROBE..........", c.name, c.ip, c.port[0].actual, ok);
                if (ok) {
                    CACHE[c.name].expiry = dt + 10 * 1000;
                    CACHE[c.name].status.status = "running";
                }
                else {
                    CACHE[c.name].expiry = dt + 1000 * 3;
                    CACHE[c.name].status.status = "shutdown";
                }
            });
        }
        else {
            (0, tcp_ping_1.ping)({ address: c.ip, timeout: 1000 }, (err, res) => {
                const ok = !(err || res.results[0].err);
                console.log("ING..........", c.name, c.ip, ok);
                const dt = new Date().getTime();
                if (ok) {
                    CACHE[c.name].expiry = dt + 10 * 1000;
                    CACHE[c.name].status.status = "running";
                }
                else {
                    CACHE[c.name].expiry = dt + 1000 * 3;
                    CACHE[c.name].status.status = "shutdown";
                }
            });
        }
        return p;
    }, CACHE);
    var busy = {};
    setInterval(() => {
        console.log(":PROB" + Object.keys(CACHE));
        var dte = new Date().getTime();
        const y = Object.entries(CACHE).reduce((p, c) => {
            if (c[1].expiry < dte || busy[c[0]])
                return p;
            const ip = c[1].status.ip;
            busy[c[0]] = true;
            ((ip || "").split(".").length > 1 ? Promise.resolve(ip) : new Promise(re => {
                const worker = new worker_threads_1.Worker('./target/worker.js', {
                    workerData: c[1].status.host
                });
                worker.once('message', (IP) => {
                    console.log('Received the hashedArray from the worker thread!', IP);
                    worker.terminate().then(() => {
                        CACHE[c[0]].status.ip = IP;
                        re(IP || "");
                    });
                });
            })).then(IP => {
                const port = c[1].status.port;
                if (port.length) {
                    console.log("PROBN", c[0], c[1].status.ip, port[0].port);
                    (0, tcp_ping_1.probe)(IP, port[0].port, (err, e) => {
                        const ok = !err && e;
                        const dt = new Date().getTime();
                        if (ok) {
                            CACHE[c[0]].expiry = dt + 10 * 1000;
                            CACHE[c[0]].status.status = "running";
                        }
                        else {
                            CACHE[c[0]].expiry = dt + 1000 * 3;
                            CACHE[c[0]].status.status = "shutdown";
                        }
                        busy[c[0]] = false;
                    });
                }
                else {
                    (0, tcp_ping_1.ping)({ address: IP, timeout: 1000 }, (err, res) => {
                        const ok = !(err || res.results[0].err);
                        const dt = new Date().getTime();
                        if (ok) {
                            CACHE[c[0]].expiry = dt + 10 * 1000;
                            CACHE[c[0]].status.status = "running";
                        }
                        else {
                            CACHE[c[0]].expiry = dt + 1000 * 3;
                            CACHE[c[0]].status.status = "shutdown";
                        }
                        busy[c[0]] = false;
                    });
                }
                return p;
            });
            return p;
        }, CACHE);
        Object.assign(CACHE, y);
    }, 1000);
});
const app = (0, express_1.default)();
app.get("/status", (req, resp) => {
    const o = Object.entries(CACHE).reduce((p, c) => {
        p[c[0]] = c[1].status;
        return p;
    }, {});
    resp.send(o);
});
app.listen(parseInt(process.env.PORT || "4205"), () => {
    console.log("listening", process.env.PORT || "4205");
});
