"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.PublishDriverFactory = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const logger = (0, sharedlibrary_1.getLog)();
const FIX_COL = ["url", "subscribed", "polling", "topic"];
class PublishDriverFactory {
    constructor(status, schema, register, ...columns) {
        this.schema = schema;
        var id = this.id();
        var url = [null, null, null, null];
        var temp = columns.reduce((p, c) => {
            if (FIX_COL.indexOf(c.name) >= 0) {
                if (c.name == FIX_COL[0])
                    url[0] = c;
                if (c.name == FIX_COL[1])
                    url[1] = c;
                if (c.name == FIX_COL[2])
                    url[2] = c;
                return p;
            }
            p.push(c);
            return p;
        }, []);
        if (!url[0]) {
            url[0] = new sharedlibrary_1.ColumnString("url", "string", undefined, false, { required: true });
        }
        if (!url[1]) {
            url[1] = new sharedlibrary_1.ColumnOptions("subscribed", [], false, undefined);
        }
        if (!url[2]) {
            url[2] = new sharedlibrary_1.ColumnInteger("polling", false);
        }
        if (!url[3]) {
            url[3] = new sharedlibrary_1.ColumnOptions("topic", [], false);
        }
        //de defaultValue:(data, session, mode)=>Promise.resolve({type:"number",value:1000})}
        this.parent = [
            url[0], ...temp, url[1], url[2]
        ];
        this.status_callback = status;
        if (register) {
            if (id in PublishDriverFactory.driver) {
                throw "Publisher driver already exist";
            }
            PublishDriverFactory.driver[id] = this;
        }
    }
    create(id, config) {
        const m = this.parent.filter(x => x.type === "string" && x.SubType === "password");
        const y = Object.assign({}, config);
        m.forEach(c => {
            if (`${y[c.name]}`.startsWith("\t")) {
                try {
                    y[c.name] = (0, sharedlibrary_1.decrypt)(Buffer.from(`${y[c.name]}`.substring(1), "base64"), sharedlibrary_1.SYSTEM_CONSTANT.SYSTEM_SECRET);
                }
                catch (ex) {
                    logger.error(ex, y[c.name]);
                }
            }
        });
        return this._create(id, config, this.status_callback, this);
    }
}
exports.PublishDriverFactory = PublishDriverFactory;
PublishDriverFactory.driver = {};
PublishDriverFactory.instances = {};
