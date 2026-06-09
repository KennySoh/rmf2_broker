"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = GetModel;
const system_1 = require("./system");
function GetModel(broadcast) {
    const model = {
        DatabaseConnection: new system_1.DatabaseConnection(broadcast),
        SavedQuery: new system_1.SavedQuery(broadcast),
        DatabaseStatus: new system_1.DatabaseStatus(broadcast),
        ProxyRequest: new system_1.ProxyRequest(broadcast)
    };
    return model;
}
