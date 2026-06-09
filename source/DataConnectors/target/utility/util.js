"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.preocessRequest = preocessRequest;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const logger = (0, sharedlibrary_1.getLog)();
function preocessRequest(resp, callback) {
    callback().then(data => {
        if (data === undefined)
            return resp.send("Success");
        resp.send(data);
    }).catch((err) => {
        logger.error(err);
        resp.status(err.code).send(err.message);
    });
}
