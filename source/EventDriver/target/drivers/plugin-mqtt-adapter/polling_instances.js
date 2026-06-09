"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.CustomPublisherInstance = void 0;
const mqtt_1 = require("mqtt");
const drivers_1 = require("@rmf/drivers");
class CustomPublisherInstance extends drivers_1.PollingInstance {
    connect(isNew) {
        var self = this;
        this.client = (0, mqtt_1.connect)(this.config.url, {
            username: this.config.userId,
            password: this.config.passwd,
            clean: true,
            clientId: this.id
        });
        try {
            if (this.config.formatter) {
                this.formatter = new Function("data", this.config.formatter);
            }
        }
        catch (ex) {
        }
        return new Promise((res, rej) => {
            if (this.client) {
                this.client.on('connect', function (err) {
                    res(self);
                });
            }
            else {
                rej();
            }
        });
    }
    _close(err) {
        if (this.client) {
            this.client.end();
        }
        return Promise.resolve();
    }
    //#region internal
    constructor(id, config, status, driver) {
        super(id, config, status, driver);
    }
    _init() { }
    down_sample(arr) {
        if (arr.length <= 100)
            return arr;
        return arr.slice(0, 100);
    }
    serializer(data) {
        try {
            return this.formatter ? this.formatter(data) : JSON.stringify(data);
        }
        catch (ex) {
            return JSON.stringify(data);
        }
    }
    //#endregion internal
    _write_data(data, topic) {
        const msg = this.serializer(data);
        if (!this.client || Buffer.isBuffer(data))
            return;
        if (this.config.topics.length === 0)
            return;
        const cl = this.client;
        const ind = topic === null ? this.config.topics : this.config.topics.filter(x => x === topic);
        if (ind.length === 0)
            ind.push(this.config.topics[0]);
        ind.forEach(x => {
            cl.publish(x, msg);
        });
    }
}
exports.CustomPublisherInstance = CustomPublisherInstance;
