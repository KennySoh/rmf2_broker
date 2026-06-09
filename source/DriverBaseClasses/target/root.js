"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.init = init;
exports.getRoot = getRoot;
const path_1 = __importDefault(require("path"));
let dd = "";
function init(dir) {
    console.log("Initial thread file location", dir, process.env.COMPILED_MODE);
    dd = dir;
}
function x(current, relPath) {
    return process.env.COMPILED_MODE === "PRODUCTION" ? dd : current;
}
function getRoot(current, relPath) {
    const xa = relPath ? path_1.default.resolve(x(current, null), relPath) : path_1.default.resolve(x(current, null));
    return xa;
}
