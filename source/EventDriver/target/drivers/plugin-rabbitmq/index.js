"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.name = name;
exports.filename = filename;
exports.streamer = streamer;
exports.publisher = publisher;
const streamer_1 = require("./streamer");
const publisher_driver_1 = require("./publisher_driver");
function name() { return "rabbitmq"; }
;
function filename() { return __dirname; }
;
function streamer(dataCB, status, register) {
    return new Promise((res, rej) => {
        try {
            res(new streamer_1.StreamerDriver(dataCB, status, register));
        }
        catch (ex) {
            rej(ex);
        }
    });
}
function publisher(schema, status, register) {
    return new Promise((res, rej) => {
        try {
            res(new publisher_driver_1.PublishDriver(schema, status, register));
        }
        catch (ex) {
            rej(ex);
        }
    });
}
