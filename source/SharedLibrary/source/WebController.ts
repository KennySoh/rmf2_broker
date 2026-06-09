import * as multer from "multer"
import * as Express from "express"
import bodyParser from "body-parser"

import { AllObject, BODY_TYPE, CB, ComplexObject,  ELEMENT_TYPE,  EndPoint, EndPoints, HasFile, METHOD, QueryParameter, QueryParameterExt, SWAGGER, SWAGGER_ELEM, SWAGGER_TYPE, SimpleObject, SwaggerManager, SwaggerMeta, VALID_CODE, isComplexModel, isSimpleModel } from "./swaggerUtil"
import { randomUUID } from "crypto"
import swaggerUi from "swagger-ui-express"
import { ProtectResponse, Protection } from "./protection"
import { isPromise } from "util/types"
import { getLog } from "."

var jsonParser = bodyParser.json()

const upload = multer.default();
const logger=getLog();

function _parseInt(s:string|null|undefined){
    if(!s)return null;
    const u=parseInt(s);
    return isNaN(u)?null:u;
}
function _parseFloat(s:string|null|undefined){
    if(!s)return null;
    const u=parseFloat(s);
    return isNaN(u)?null:u;
}

export interface ErrorResponse {
    code: number, message:string
}
function getParam(param: (QueryParameter<any,any>|QueryParameterExt<any,any>)[], val : KeyValuePair<string[]|string|undefined>){
    return param.reduce((p:undefined|KeyValuePair<(null|element_type)[]|null|element_type>,c)=>{
        let v = val[c.name];
        if(v===undefined)return p;
        p=p||{};
        if(c.type==="strarray" || Array.isArray(v)){
            v = Array.isArray(v)?v:[v];

            if(v.length===0){p[c.name] = null;return p;}
            const y = c.type==="strarray"?c.subType:c.type;
            const tt = typeof y==="string"?y: y.type;
            switch(c.type==="strarray"?c.type: tt){
                case "strarray":p[c.name] = v.map(v=>{
                    switch(c.subType){
                        case "boolean": return  v==="1" || v==="true";
                        case "integer": return _parseInt(v);
                        case "number": return _parseFloat(v);
                        default: return v?`${v}`:""
                    }    
                });return p;
                case "boolean": p[c.name] = v.map(v=> v==="1" || v==="true"); return p;
                case "integer": p[c.name] = v.map(v=>_parseInt(v));return p;
                case "number": p[c.name] = v.map(v=>_parseFloat(v));return p;
                default: p[c.name] = v;
            }
            return p;
        }
        if(v===undefined){p[c.name]=null;return p;}
        const tt = typeof c.type==="string"?c.type: c.type.type;
        switch(tt){
           case "boolean": p[c.name] = v==="1" || v==="true"; return p;
            case "integer": p[c.name] = _parseInt(v);return p;
            case "number": p[c.name] = _parseFloat(v);return p;
            default: p[c.name] = v;
        }
        return p;
    },undefined);
}
function processd(data:KeyValuePair<element_type|null|element_type[]>,parent:string,model:SimpleObject,_file:KeyValuePair<globalThis.Express.Multer.File|undefined>){
    return Object.entries(model.subType||{}).reduce((x:BODY_TYPE,y)=>{
        const u = y[1];
        if(isComplexModel(u))return x;
        if(isSimpleModel(u)){
            x[y[0]] = processd(data, `${parent}.${y[0]}`,u,_file);
            return x;
        }
        const ky=`${parent}.${y[0]}`
        if(y[1].type==="file"){
            const file = _file[ky];
            x[y[0]]=file?{
                filename: file.filename, originalname: file.originalname, size: file.size, mime: file.mimetype, data: file.buffer
            }:null;
        }else{
            x[y[0]]=data[ky];
        }
        return x;
    },{})
}
export abstract class WebController<U extends string, T extends ProtectResponse<U>> {
    abstract id():string
    _endpoints?: EndPoints ;
    static allEndPoint: KeyValuePair<EndPoint[]> = {}
    static allSchemas: KeyValuePair<KeyValuePair<SimpleObject>> = {};
    protection:KeyValuePair<Protection<U,T>>={};

    readonly baseUrl:string
    private rou:Express.Router;
    get endpoints (){ return this._endpoints||{};} 
    get endPointList(){
        return  Object.values(this.endpoints).reduce((p:EndPoint[],c)=>{
            return Object.values(c).reduce((x,y)=>{if(y)p.push(y);return p;},p)
        },[]);
    }

    create(root:string,route:[string,EndPoint<any,any,any,any>]){
        const method=route[0] as METHOD, rurl = root;
        const ep = route[1];
        const hasFile = ep.body && HasFile(ep.body);
        const arr = WebController.allEndPoint[this.baseUrl||"/"]||[];
        arr.push(ep);
        WebController.allEndPoint[this.baseUrl||"/"] = arr;
        const url =ep.url+ "/"+(ep.param||[]).map(x=>`:${x.name}${x.required?"":"?"}`).join("/");
        const cb = (request: Express.Request,response:Express.Response, next:Express.NextFunction)=>{
            const h=request.headers||{};
            const param = getParam(ep.param||[],request.params);
            const query = getParam(ep.query||[],request.query as KeyValuePair<string[]|string>)||{};
            const header = getParam(ep.header||[],h);
            const cookie = getParam(ep.cookie||[],request.cookies);
            const ay = (ep.protection ? ep.protection.reduce((p:Promise<T|null>,c)=>{
                return new Promise((Res,Rej)=>{
                    p.then(ok=>{
                        const pp = this.protection[c];
                        if(!pp || ok)return Res(ok);;
                        pp.protect(request,response,next).then(x=>{
                            Res(x);
                        }).catch(ex=>{
                            Rej(c);
                        })
                    }).catch(Rej);
                });
            },Promise.resolve(null)) : Promise.resolve<T|null>(null));
            const self=this;
            const resp=response;
            ay.then((user)=>{
                
                let m= request.body
                
                if(ep.body && hasFile && isSimpleModel(ep.body)){
                    const ffs = (Array.isArray(request.files) ? request.files : []).reduce((p:KeyValuePair<globalThis.Express.Multer.File|undefined>,c)=>{
                        p[c.fieldname] = c;
                        return p;
                    },{})
                    const y= ep.body
                    m =y.type==="object" ? Object.entries(y.subType||{}).reduce((p:BODY_TYPE,c)=>{
                        if(isComplexModel(c[1]))return p;
                        if(isSimpleModel(c[1])){
                            p[c[0]]=processd(request.body,c[0],c[1],ffs)
                            return p;
                        }
                        if(c[1].type==="file"){
                            //filename:string,size:integer,mime:string,data:Buffer
                            const ff = ffs[c[0]];
                            p[c[0]]=ff?{
                                filename: ff.filename||ff.originalname, originalname: ff.originalname, size: ff.size, mime: ff.mimetype, data: ff.buffer
                            } :null;
                        }else{
                            p[c[0]]=request.body[c[0]];
                        }
                        return p;
                    },{}):request.body;
                }
                
                const opt = { header, query, param, body: m, cookie, user } ;
                if(ep.callback){
                    try{
                        const u = (ep.callback.apply(self,[opt as any]));
                        if(isPromise(u)){
                            u.then(reply=>{
                                resp.send(reply);
                            }).catch(ex=>{
                                if(ex.code && ex.message){
                                    logger.error(ex);
                                    return resp.status(ex.code).send(ex.message);
                                }
                                resp.status(500).send({code:500, message:`${ex}`})
                            })
                        }else{
                            resp.send(u);
                        }
                        
                        
                    }catch(ex:any){
                        if(ex.code && ex.message){
                            logger.error(ex);
                            return resp.status(ex.code).send(ex.message);
                        }
                        resp.status(500).send({code:500, message:`${ex}`})
                    }
                }else{
                    response.status(503).send({code:503, message:"no callback defined"})
                }
                
            }).catch(ex=>{
                return response.status(403).send({code:403, message:`Unauthorized by ${ex}`})
            });
            
            
        }
        if(hasFile){
            this.rou[method](url,upload.any(),cb.bind(this));
        }else{
            this.rou[method](url,upload.any(),cb.bind(this));
        }
    }
    
    constructor(app: Express.Router, baseUrl?:string, protect?:KeyValuePair<Protection<U,T>>){
        this.protection = protect||{};
        baseUrl=baseUrl||"";
        this.baseUrl=baseUrl;
        app.use( jsonParser);
        this.rou = Express.Router();
        
        Object.entries(this.endpoints).forEach(routes=>{
            Object.entries(routes[1]).forEach(route=>{
                this.create(routes[0] as METHOD,route);

            })
        })
        
         
        app.use(baseUrl?`${baseUrl}`:"/",this.rou);
    }

    

    addRoute<HEADER extends KeyValuePair<element_type|null>=KeyValuePair<element_type|null> ,
        PARAMS extends KeyValuePair<element_type|null>=KeyValuePair<element_type|null>,
        QUERY extends KeyValuePair<((null|element_type)[]|element_type|null)>=KeyValuePair<(null|element_type)[]|element_type|null>,BODY extends BODY_TYPE=BODY_TYPE> 
    (url:string,method:METHOD,callback:CB<HEADER,PARAMS,QUERY,BODY>,meta?:{
        tag?:string, operationId:string, description?:string,label?:string,
        cookie?:QueryParameter<SWAGGER_ELEM|SWAGGER_TYPE>[],
        param?:QueryParameter<SWAGGER_ELEM|SWAGGER_TYPE>[],
        header?:QueryParameter<SWAGGER_ELEM|SWAGGER_TYPE>[],
        query?:ELEMENT_TYPE[],
        body?:ComplexObject|SimpleObject,
        summary?:string,
        deprecated:boolean,
        response: {[
            key in typeof VALID_CODE[number]
        ]?: [ KeyValuePair<  {description?:string,response:AllObject<SWAGGER_ELEM>} > , string]
        }
    } ){
        const routeId=meta?.operationId || `${meta?.label||randomUUID()}@${url}`;
        const y = this.endpoints[routeId]||{}
        const m=url.split("/");
        const EP : EndPoint<HEADER ,PARAMS,BODY,QUERY> = {
            operationId:routeId, url, method, className:this.id(), callback, tag:meta?.tag,funcName:m[m.length-1], response:{}, deprecated: !!meta?.deprecated,
        }
        meta?.query?.forEach(x=>{
            if(typeof x.type==="string")return;
        })
        y[method]=Object.assign<EndPoint<HEADER ,PARAMS,BODY,QUERY>,Partial<EndPoint>>(EP,meta||{});
        this.endpoints[routeId]=y;
        const sy = WebController.allEndPoint[this.baseUrl||"/"]||[]
        sy.push(EP as any);
        WebController.allEndPoint[this.baseUrl||"/"]=sy;
        this.create(url,[method,EP]);
    }
    
    
    static serveSwagger(manager:SwaggerManager, app:Express.Router, url:string, config?:Partial<SwaggerMeta>, tag?:KeyValuePair<string>){
        const swagger = manager.getSwaggerContent(config,tag||{});
        app.get("/swagger.json",(req,resp)=>{
            resp.send(swagger);
        })
        app.use(url.startsWith("/")?url:`/${url}`,swaggerUi.serve,(a:Express.Request,b:Express.Response,c:Express.NextFunction)=>{
            c();
        }, swaggerUi.setup(swagger));
        return swagger;
    }
    static getTypeScriptArgu(){
        function getName(s:string){
            if(s.indexOf(" ")>=0 || s.indexOf("\t")>=0)return `"${s}"`;
            return s;
        } 
        function getStr(mode: SimpleObject|ComplexObject|QueryParameterExt<SWAGGER|SWAGGER_TYPE>|QueryParameter<SWAGGER|SWAGGER_TYPE>):string{
            if(isComplexModel(mode)){
                return mode.type.map(x=>getStr(x)).join("|");
            }
            if(isSimpleModel(mode)){
                const y = mode;
                const u = "{"+Object.entries(y.subType||{}).reduce((p:string[],c)=>{
                    p.push(`${getName(c[0])}${c[1].required?"":"?"}:${getStr(c[1])}`)
                    return p;   
                },[]).join(", ") + "}"
                return y.type==="array" ?  `${u}[]` : u;
            }
            const mt = typeof mode.type==="string"?mode.type:mode.type.type;
            const en = mode.enum?.length ? "("+mode.enum.map(x=>typeof x==="number"?`${x}`:`"${x}"`).join("|")+")" : mt;
            switch(mode.type){
                case "file": return `{filename:string,size:integer,mime:string,data:Buffer}`;
                case "strarray":{
                    const t2 = mt==="file" ? "string": en;
                    return `${t2}${mt==="file"?"/*file*/":""}[]`;
                }
                default: return `${en}`;
            }
        }


        Object.values(this.allEndPoint).forEach(x=>{
            x.forEach(ep=>{
                const header=ep.header?.length? "header:{ "+(ep.header||[]).reduce((p:string[],c)=>{
                    p.push(`${getName(c.name)}${c.required?"":"?"}:${getStr(c)}`);
                    return p;
                },[]).join(", ")+" }" : ""

                const params= ep.param?.length ? "param:{ "+(ep.param||[]).reduce((p:string[],c)=>{
                    p.push(`${getName(c.name)}${c.required?"":"?"}:${getStr(c)}`);
                    return p;
                },[]).join(", ")+" }": ""

                const cookie= ep.cookie?.length ? "cookie:{ "+(ep.cookie||[]).reduce((p:string[],c)=>{
                    p.push(`${getName(c.name)}${c.required?"":"?"}:${getStr(c)}`);
                    return p;
                },[]).join(", ")+" }": ""

                const query= ep.query?.length ? "query:{ "+(ep.query||[]).reduce((p:string[],c)=>{
                    p.push(`${getName(c.name)}${c.required?"":"?"}:${getStr(c)}`);
                    return p;
                },[]).join(", ")+" }": ""
                
                const body = ep.body ?  "body:"+getStr(ep.body) : "";
                const o = Object.entries(ep.response).filter(x=>parseInt(x[0])<300).map((x:[string,[KeyValuePair<any>,string|null]])=>{
                    return getStr(x[1][0].response);
                }).join("|");
                const x = [header,params,query,body,cookie].filter(x=>x.length).join(", ")
            });
        })
    }
}

