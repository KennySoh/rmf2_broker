"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.StreamerDriver = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const instance_1 = require("./instance");
const drivers_1 = require("@rmf/drivers");
class StreamerDriver extends drivers_1.StreamDriverFactory {
    constructor(data, status, register) {
        super(data, status, register, new sharedlibrary_1.ColumnString("protocol", "string"), new sharedlibrary_1.ColumnString("userId", "string"), new sharedlibrary_1.ColumnString("password", "password"), new sharedlibrary_1.ColumnString("dataCallback", "multiline"), new sharedlibrary_1.ColumnString("vhost", "string"), new sharedlibrary_1.ColumnOptions("queue", [], false));
        this.subscribe_type = { mode: "table", field: [{ label: "topic", type: "string" }] };
        this.display = "RabbitMQ broker";
    }
    _connect(id, config, data, status) {
        return new instance_1.StreamerInstance(id, config, data, status, this).connect();
    }
    id() {
        return "plugin-rabbitmq";
    }
    prefix() {
        return "amqp://";
    }
}
exports.StreamerDriver = StreamerDriver;
