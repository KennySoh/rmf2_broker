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
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || function (mod) {
    if (mod && mod.__esModule) return mod;
    var result = {};
    if (mod != null) for (var k in mod) if (k !== "default" && Object.prototype.hasOwnProperty.call(mod, k)) __createBinding(result, mod, k);
    __setModuleDefault(result, mod);
    return result;
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const drivers_1 = require("@rmf/drivers");
const fs_1 = __importDefault(require("fs"));
const path_1 = __importDefault(require("path"));
require("@rmf/databasedriver");
const p = path_1.default.resolve(__dirname, "../package.json");
const DRS = Object.keys(drivers_1.DbDriver.drivers);
const SEL = DRS.filter(k => { var _a; return k.toLowerCase() === ((_a = process.argv[2]) === null || _a === void 0 ? void 0 : _a.toLowerCase()); })[0];
if (!SEL) {
    console.log("please enter \n", DRS);
}
const dr = drivers_1.DbDriver.drivers[SEL];
let func = null;
if (process.argv[3]) {
    const q = fs_1.default.createWriteStream(process.argv[3], { encoding: "utf-8" });
    func = (...t) => q.write(t.map(x => `${x}`).join("") + "\n", () => { });
}
const af = func || console.log;
fs_1.default.readFile(p, { encoding: "utf-8" }, (err, data) => {
    const x = JSON.parse(data).dependencies || {};
    Promise.all(Object.keys(x).map(k => new Promise(rr => {
        Promise.resolve(`${k}`).then(s => __importStar(require(s))).then((seed) => {
            console.log("loading sseed", k, seed === null || seed === void 0 ? void 0 : seed.seed);
            if (seed === null || seed === void 0 ? void 0 : seed.seed) {
                seed.seed(() => { });
                rr();
            }
            else {
                rr();
            }
        }).catch(x => {
            console.error(x);
            rr();
        });
    }))).finally(() => {
        const y = drivers_1.TableDataDB.all_avail.reduce((p, a) => {
            if (a.isView)
                return p;
            p[a.schema || ""] = p[a.schema || ""] || {};
            p[a.schema || ""][a.table] = a;
            return p;
        }, {});
        console.log(Object.keys(y));
        Object.entries(y).forEach(schema => {
            Object.entries(schema[1]).forEach(t => {
                console.log("-- ", schema[0], "\t----\t", t[0]);
                af(dr.createSql(t[1]));
            });
        });
    });
});
