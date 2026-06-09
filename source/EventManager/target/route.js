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
class ConnectionRoute extends sharedlibrary_1.WebController {
    id() {
        return "Context Event Adapterr";
    }
    send(web) {
        if (this.broadcast) {
            this.broadcast("rmf2:to:jobloader", "urn:rmf2:to:jobloader:command", {
                command: "start"
            }, new Date(), null);
            return "OK";
        }
        else {
            return "failed";
        }
    }
    constructor(app, protect, broadcast) {
        super(app, "/event");
        this.broadcast = broadcast;
        //tableCurdRoute(this,OrionEventDataModel.instance,"event",orionDataModelConfig())
    }
}
exports.default = ConnectionRoute;
__decorate([
    (0, sharedlibrary_1.endPoint)("post", "/command", { tag: "Commands" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], ConnectionRoute.prototype, "send", null);
