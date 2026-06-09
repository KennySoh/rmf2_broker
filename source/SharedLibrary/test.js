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
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const swaggerUtil2_1 = require("./target/swaggerUtil2");
const WebController_1 = require("./target/WebController");
const express_1 = __importDefault(require("express"));
class Func extends WebController_1.WebController {
    id() { return "Func"; }
    constructor(rou) {
        super(rou, "/test");
    }
    /*
        @response("204",{name:"", mode:"oneOf",type:[
                FromObject("K1",{data:[{d:1,e:2,f:"3"}], count:1}),
                {mode:"", name:"MSG", type:"object",example:{}, subType:{message:{name:"",mode:"", type:"string"}}},
                {mode:"", name:"", type:"object",example:{}, subType:{data:{name:"",mode:"", type:"string"}}}
            ]
        })*/
    run(a) {
        return Promise.resolve({});
    }
    run2(a) {
        console.log(JSON.stringify(a, undefined, "  "));
        return Promise.resolve({});
    }
}
__decorate([
    (0, swaggerUtil2_1.query)("xxx", "strarray", { subtype: "number", options: [1, 2, 3] }),
    (0, swaggerUtil2_1.query)("qqq", { type: "string", maxLength: 8, default: "xyz" }),
    (0, swaggerUtil2_1.query)("aaa", { type: "integer", maximum: 32 }),
    (0, swaggerUtil2_1.param)("veri", "number"),
    (0, swaggerUtil2_1.body)({
        type: "object", name: "TEST_BODY", mode: "", subType: {
            data: { type: "object", mode: undefined, name: "", subType: {
                    dum: { type: "string", mode: undefined, name: "", enum: ["a", "b", "c"] }
                } }
        }
    }),
    (0, swaggerUtil2_1.endPoint)("post", "/temp", { tag: undefined, description: undefined, summary: "test 0123" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], Func.prototype, "run", null);
__decorate([
    (0, swaggerUtil2_1.query)("aaa", { type: "integer", maximum: 32 }),
    (0, swaggerUtil2_1.body)({
        type: "object", name: "TEST2", required: true, mode: "", subType: {
            data: { type: "object", mode: undefined, name: "", subType: {
                    file: { type: "file", mode: undefined, name: "", example: undefined },
                    dum: { type: "string", mode: undefined, name: "", enum: ["a", "b", "c"] }
                } }
        }
    }),
    (0, swaggerUtil2_1.response)("200", { mode: "", type: "string", name: "", example: "OK" }),
    (0, swaggerUtil2_1.endPoint)("post", "/temp", { tag: undefined, description: undefined, summary: "test 0123" }),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", void 0)
], Func.prototype, "run2", null);
const cfg = {
    openapi: "3.0.1",
    info: {
        version: "1", title: "test", contact: { name: "sinwah" },
        license: { name: "license", url: "/" }
    },
    host: "localhost",
    basePath: "/",
    schemas: ["http"],
    consumes: [],
    produces: []
};
const swagger = new swaggerUtil2_1.SwaggerManager();
const app = (0, express_1.default)();
const mo = new Func(app);
swagger.addEndPoint(mo.baseUrl, ...mo.endPointList);
WebController_1.WebController.serveSwagger(swagger, app, "docs", cfg);
app.use(express_1.default.json());
app.use(express_1.default.urlencoded({ extended: true }));
app.listen(4000, () => {
    console.log("done");
    WebController_1.WebController.getTypeScriptArgu();
});
