"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getDataModel = getDataModel;
const js_yaml_1 = __importDefault(require("js-yaml"));
const fs_1 = __importDefault(require("fs"));
const entities_1 = require("../entities");
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const webappmodule_1 = require("@rmf/webappmodule");
const logger = (0, sharedlibrary_1.getLog)("local");
function getDataModel(url, isNew, broadcast) {
    const schema = (0, sharedlibrary_1.replaceAll)(url, "\\", "/").split("/");
    const file = schema[schema.length - 1];
    return new Promise((res, rej) => {
        const pro = schema[0].toLowerCase() === ("https:") || schema[0].toLowerCase() === ("http:") ?
            new Promise(res => {
                fetch(url).then(d => {
                    res(d.text());
                });
            }) : new Promise(res => {
            if (url.endsWith(".yaml")) {
                fs_1.default.readFile(url, { encoding: "utf-8" }, (err, data) => {
                    data ? res(data) : rej("no file found");
                });
            }
            else {
                (entities_1.YamlModel.instance || new entities_1.YamlModel(broadcast)).read({ criteria: { key: "id", doc: { key: "$eq", doc: url } } }).then(x => {
                    var _a;
                    if (!((_a = x.data[0]) === null || _a === void 0 ? void 0 : _a.fileData))
                        return rej("no model found");
                    res(x.data[0].fileData);
                });
            }
        });
        pro.then(d => {
            const yam = js_yaml_1.default.load(d);
            logger.info(yam);
            const y = Object.entries(yam).reduce((p, k) => {
                const y = k[1].properties;
                const u = Object.entries(y || {}).reduce((p, c) => {
                    const t = c[1];
                    if (t) {
                        t.typeName = c[1].type;
                    }
                    c[1].type = (0, sharedlibrary_1.fixType)(c[1].type);
                    p[c[0]] = (0, webappmodule_1.ProcessYamlNode)(c[1], c[0], isNew);
                    return p;
                }, {});
                p.push([k[0], u]);
                return p;
            }, []);
            if (y.length !== 1)
                return rej(new sharedlibrary_1.ExtError(500, "invalid yaml " + url + " (" + y.length + ")"));
            res(y[0][1]);
        });
    });
}
