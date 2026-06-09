"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.PublishDriver = void 0;
/*import { Columns, Publisher } from "@orca/server-interfaces"
import { WebAppConfig } from "@orca/server-interfaces/source/definition"
import { Version, all_avail_schema, statusCallback } from "@orca/shared_utility/declare/library/definition"*/
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const polling_instances_1 = require("./polling_instances");
const drivers_1 = require("@rmf/drivers");
const config_columns = [
    new sharedlibrary_1.ColumnString("userId", "string"),
    new sharedlibrary_1.ColumnString("passwd", "password"),
    new sharedlibrary_1.ColumnString("formatter", "multiline"),
    new sharedlibrary_1.ColumnInteger("polling")
];
class PublishDriver extends drivers_1.PublishDriverFactory {
    constructor(schema, status, register) {
        super(status, schema, register, ...config_columns);
        this.display = "MQTT publisher";
    }
    //#endregion internal
    id() {
        return "plugin-mqtt-adapter";
    }
    prefix() {
        return "mqtt://";
    }
    _create(id, config, status, driver) {
        return new polling_instances_1.CustomPublisherInstance(id, config, status, this);
    }
}
exports.PublishDriver = PublishDriver;
