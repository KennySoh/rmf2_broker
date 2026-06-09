"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
Object.defineProperty(exports, "__esModule", { value: true });
const sharedlibrary_1 = require("@rmf/sharedlibrary");
const _1 = require(".");
class ConnectionRoute extends sharedlibrary_1.WebController {
    id() {
        return "Data Logger Route";
    }
    constructor(app, write, protect) {
        super(app, "/logger");
        this.write = write;
    }
    writeData(web) {
        var _a;
        console.log(web.param.type, web.body);
        if ((_a = web.body) === null || _a === void 0 ? void 0 : _a.data) {
            return this.write(web.body.data || []);
        }
        return Promise.resolve("failed");
    }
    read(web) {
        return _1.TimeSeriesLogger.instance.read({ criteria: { key: "type", doc: { key: "$like", doc: `%${web.param.type}%` } } });
    }
}
exports.default = ConnectionRoute;
__decorate([
    (0, sharedlibrary_1.param)("type", "string", { required: true }),
    (0, sharedlibrary_1.body)({ type: "object", subType: { data: { type: "array", subType: {}, mode: "", name: "" } }, name: "", mode: "" }),
    (0, sharedlibrary_1.endPoint)("post", "/insert"),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "writeData", null);
__decorate([
    (0, sharedlibrary_1.param)("type", "string", { required: true }),
    (0, sharedlibrary_1.endPoint)("get", "/query"),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "read", null);
