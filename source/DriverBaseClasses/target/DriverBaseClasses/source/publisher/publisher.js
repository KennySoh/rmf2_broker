"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.EventInstance = exports.PollingInstance = exports.PublishInstance = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const driver_1 = require("./driver");
const logger = (0, sharedlibrary_1.getLog)();
class PublishInstance {
    get isEnable() { return this.config.active !== false; }
    constructor(id, config, status, driver) {
        //#region internal
        this.subscribed = { data: {}, status: {} };
        this.cache = { data: {}, status: {} };
        this.current_status = "unknown";
        this.__internal = false;
        this.driver = driver;
        this.id = id;
        this.config = config;
        this.__status = status;
        driver_1.PublishDriverFactory.instances[this.id] = this;
        this.driver = driver;
    }
    update_data(type, id, data, timestamp, topic) {
        if (!this.isEnable || Buffer.isBuffer(data))
            return false;
        if (!this.config.filter)
            return true;
        if (type === "status") {
            if (this.subscribed.status[id]) {
                this.cache.status[id] = data;
                return true;
            }
            else {
                return false;
            }
        }
        else {
            if (this.subscribed.data[id]) {
                this.cache.data[id] = Object.assign(this.cache.data[id] || {}, data);
                return true;
            }
            return false;
        }
    }
    process() {
        if (Object.keys(this.cache.data).length == 0 || Object.keys(this.cache.status).length === 0)
            return;
        this.write_data(this.cache, null);
        this.cache = { data: {}, status: {} };
    }
    run(isNew) {
        this.status(this.id, "created", new Date());
        return new Promise((resolve, reject) => {
            this._connect(isNew).then(client => {
                this.status(this.id, "connected", new Date());
                this.handle = setInterval(() => {
                    this.process();
                }, this.config.polling || 1000);
                resolve();
            }).catch((ex) => {
                this.status(this.id, "error", new Date());
                reject(ex);
            });
        });
    }
    stop(errReason) {
        if (this.handle) {
            clearInterval(this.handle);
        }
        return new Promise(resolve => {
            this.close().then(() => {
                resolve();
                this.status(this.id, errReason ? "error" : "closed", new Date());
            }).catch(ex => {
                logger.error(ex);
                resolve();
            });
        });
    }
    status(id, status, timestamp) {
        if (this.current_status != status) {
            this.current_status = status;
            this.__status("publisher", id, status, timestamp);
        }
    }
    get_status() {
        return this.current_status;
    }
    //#endregion internal
    _connect(isNew) {
        return new Promise((res, rej) => {
            this.connect(isNew).then(() => {
                this.status(this.id, "connected", new Date());
                res(this);
            }).catch(() => {
                this.status(this.id, "error", new Date());
                rej();
            });
        });
    }
    close(err) {
        return new Promise(res => {
            if (this.handle)
                clearInterval(this.handle);
            this._close(err).then(() => {
                if (err) {
                    if (this.__internal == false) {
                        this.__internal = true;
                        setTimeout(() => {
                            this.run(true).then(() => {
                                this.__internal = false;
                            }).catch(() => {
                                this.__internal = false;
                                this.close("error");
                            });
                        }, 18000);
                    }
                }
                res();
            });
        });
    }
}
exports.PublishInstance = PublishInstance;
class PollingInstance extends PublishInstance {
    //#region internal
    constructor(id, config, status, driver) {
        super(id, config, status, driver);
    }
    write_data(data, topic) {
        try {
            this._write_data(data, topic);
        }
        catch (ex) {
            this.close("Error write on publish polling").finally(() => { });
        }
    }
}
exports.PollingInstance = PollingInstance;
class EventInstance extends PublishInstance {
    //#region internal
    constructor(id, config, status, driver) {
        super(id, config, status, driver);
    }
    write_data(data, topic) { }
    update_data(type, id, data, timestamp, topic) {
        var check = super.update_data(type, id, data, timestamp, topic);
        if (check) {
            try {
                this.publish(type, id, sharedlibrary_1.SYSTEM_CONSTANT.HOST, data, timestamp, topic);
            }
            catch (ex) {
                this.close("error publishing event").finally(() => { });
                return false;
            }
            return true;
        }
        return false;
    }
}
exports.EventInstance = EventInstance;
