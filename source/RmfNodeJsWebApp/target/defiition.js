"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.FuncParam = void 0;
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const crypto_1 = require("crypto");
class FuncParam {
    constructor() {
        this.CACHE = {};
    }
    get UUID() { return "urn:" + (0, sharedlibrary_1.replaceAll)((0, crypto_1.randomUUID)(), "-", ":"); }
    get TIME() { return new Date(); }
    get APP_NAME() { return sharedlibrary_1.SYSTEM_CONSTANT.APP_NAME; }
    Counter(label, size = 5) {
        const ret = (this.CACHE[label] || 0) + 1;
        this.CACHE[label] = ret;
        return `${ret}`.padStart(size, "0");
    }
}
exports.FuncParam = FuncParam;
FuncParam.inst = new FuncParam();
