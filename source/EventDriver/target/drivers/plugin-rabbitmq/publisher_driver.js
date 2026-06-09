"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.PublishDriver = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const event_instances_1 = require("./event_instances");
const drivers_1 = require("@rmf/drivers");
const config_columns = [
    new sharedlibrary_1.ColumnString("userId", "string"),
    new sharedlibrary_1.ColumnString("password", "password"),
    new sharedlibrary_1.ColumnString("formatter", "multiline"),
    new sharedlibrary_1.ColumnString("vhost", "string"),
    new sharedlibrary_1.ColumnString("protocol", "string")
];
class PublishDriver extends drivers_1.PublishDriverFactory {
    constructor(schema, status, register) {
        super(status, schema, register, ...config_columns);
        this.display = "mq_publisher";
    }
    //#endregion internal
    id() {
        return "plugin-rabbitmq";
    }
    prefix() {
        return "amqp://";
    }
    _create(id, config, status, driver) {
        return new event_instances_1.CustomPublisherInstance(id, config, status, this);
    }
}
exports.PublishDriver = PublishDriver;
