"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getConnectionConfig = getConnectionConfig;
exports.getStreamConfig = getStreamConfig;
exports.getPublishConfig = getPublishConfig;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const drivers_1 = require("@rmf/drivers");
const logger = (0, sharedlibrary_1.getLog)();
function testConfig(driv, config) {
    const driver = Object.entries(drivers_1.DbDriver.drivers).filter(x => x[0].toLowerCase() === driv.trim().toLowerCase())[0];
    return new Promise((res, rej) => {
        if (!driver)
            logger.debug(Object.keys(drivers_1.DbDriver.drivers), "............", driv.trim());
        driver[1].connect(config).then(c => {
            c.close().finally(() => {
                res();
            });
        }).catch(() => {
            rej("unable to connect, please remove <systemdb.config to change connection");
        });
    });
}
function getConfig(columns, init, config) {
    Object.entries(config).reduce((p, c) => {
        p[c[0].toLowerCase()] = c[1];
        return p;
    }, {});
    return columns.reduce((pp, c) => {
        const val = config[c.name.toLowerCase()];
        const p = pp;
        if (c.name in init)
            return p;
        p[c.name] = (0, sharedlibrary_1.getConfigColumn)(c, val);
        return p;
    }, init);
}
function getConnectionConfig(str) {
    const { driver, config } = (0, sharedlibrary_1.getGenericConfig)(str);
    const _driver = Object.entries(drivers_1.DbDriver.drivers).filter(x => x[0].toLowerCase() === driver.toLowerCase())[0];
    if (!_driver) {
        logger.error("DB Driver not found", driver, Object.keys(drivers_1.DbDriver.drivers));
        return null;
    }
    const dbdriver = _driver[1];
    const cfg = getConfig(dbdriver.config(), { host: config.host || "" }, config);
    return { driver: _driver[0], name: config.name || (config.host + _driver[0]), config: cfg };
}
function getStreamConfig(str) {
    const { driver, config } = (0, sharedlibrary_1.getGenericConfig)(str);
    const _driver = Object.entries(drivers_1.StreamDriverFactory.driver).filter(x => x[0].toLowerCase() === driver.toLowerCase())[0];
    if (!_driver) {
        logger.error("Stream Driver not found", driver, Object.keys(drivers_1.StreamDriverFactory.driver));
        return null;
    }
    const dbdriver = _driver[1];
    const cfg = getConfig(dbdriver.parent, { url: config.url || "", topics: config.topics ? config.topics.split(",") : [] }, config);
    return { driver: _driver[0], name: config.name || (config.host + _driver[0]), config: cfg };
}
function getPublishConfig(str) {
    var _a;
    const { driver, config } = (0, sharedlibrary_1.getGenericConfig)(str);
    const _driver = Object.entries(drivers_1.PublishDriverFactory.driver).filter(x => x[0].toLowerCase() === driver.toLowerCase())[0];
    if (!_driver) {
        logger.error("Publish Driver not found", driver, Object.keys(drivers_1.PublishDriverFactory.driver));
        return null;
    }
    const dbdriver = _driver[1];
    const cfg = getConfig(dbdriver.parent, {
        url: config.url || "",
        polling: config.polling ? parseInt(config.polling) : 0,
        filter: ((_a = config.filter) === null || _a === void 0 ? void 0 : _a.toUpperCase()) === "Y",
        topics: config.topics ? config.topics.split(",") : [],
    }, config);
    return { driver: _driver[0], name: config.name || (config.host + _driver[0]), config: cfg };
}
/**
 *     url:string
    polling:number,
    filter:boolean
    topics:string[]
 */ 
