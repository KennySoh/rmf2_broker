"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SqlServer = void 0;
const DatabaseServer_1 = require("./DatabaseServer");
const DataConnection_1 = require("./DataConnection");
exports.SqlServer = {
    DatabaseServer: DatabaseServer_1.DatabaseServer, DatabaseConnection: DataConnection_1.DatabaseConnection
};
new DatabaseServer_1.DatabaseServer();
