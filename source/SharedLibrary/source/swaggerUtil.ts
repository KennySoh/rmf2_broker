import { isElement } from "./utility"
import { randomUUID } from "crypto"

//#region DEFINITION
export type SwaggerHeader = {
    version:string, title: string, description?:string, termsOfService?:string, contact : {name:string, email?:string, url?:string},
    license : {name:string, url?:string}
}

export type SwaggerMeta<S extends Partial<SwaggerHeader> = Partial<SwaggerHeader>> = {
    info : S,

    host: string[]|string,
    basePath: string[]|string,
    schemas: ("http"|"https")[],
    consumes: string[],
    produces:string[] ,
    servers?:string[]
}&({swagger:"2.0"}|{openapi:string})

export const SwaggerElemType = ["string","number","integer","boolean"] as const
export const SwaggerType = [...SwaggerElemType,"file"] as const

export type SWAGGER_ELEM = typeof SwaggerElemType[number]
export type SWAGGER = typeof SwaggerType[number]


export type SWAGGER_TYPE_NUM = {
    type:"number"|"integer", 
    minimum?:number, maximum?:number,exclusiveMinimum?:boolean, exclusiveMaximum?:boolean,multipleOf?:number,options?:number[],default?:number
}

export type SWAGGER_TYPE_STR = {
    type:"string",
    minLength?:number,maxLength?:number, format?:string, pattern?:string,enum?:string[],default?:string
}
export type SWAGGER_TYPE = SWAGGER_TYPE_STR|SWAGGER_TYPE_NUM

export type SWAGGER_STR_TYPES = typeof SwaggerElemType[0] | SWAGGER_TYPE_STR
export type SWAGGER_NUM_TYPES = typeof SwaggerElemType[1] |  typeof SwaggerElemType[2] | SWAGGER_TYPE_NUM

export type FILE_TYPE = {
    filename:string, originalname:string, size:number, mime:string, data: Buffer
}
export type  DATA_TYPE = KeyValuePair<element_type[]|element_type|null|DATA_TYPE>;

export type BODY_TYPE = KeyValuePair<FILE_TYPE|null|element_type[]|element_type|BODY_TYPE>;

export interface QueryParameter<U extends SWAGGER|SWAGGER_TYPE, EN=U extends SWAGGER_STR_TYPES ? string[] : U extends SWAGGER_NUM_TYPES ? number[]: undefined>  {
    name: string,
    type: U,
    description?:string,
    enum?:EN
    required?:boolean
    example?: serializable
    mode?:""
    subType?:undefined
}

export type QueryParameterExt<U extends SWAGGER|SWAGGER_TYPE, EN=U extends SWAGGER_STR_TYPES ? string[] : U extends SWAGGER_NUM_TYPES ? number[]: undefined> = {
    name: string,
    type: "strarray"
    description?:string
    enum?:EN
    required?:boolean
    example?: serializable
    mode?:"",
    subType: U
}|QueryParameter<SWAGGER|SWAGGER_TYPE>;
export type SimpleObject =
(
    {name?:string, subType:  KeyValuePair<SimpleObject|ComplexObject|QueryParameter<SWAGGER|SWAGGER_TYPE>|QueryParameterExt<SWAGGER|SWAGGER_TYPE>>} |
    {name:string, subType:undefined }
)
&
({
    flatten?:boolean,
    required?:boolean
    mode:""|undefined
    type: "object" ;
    description?:string
    
    example?: JSONObject
} | {
    
    required?:boolean
    mode:""|undefined
    type:  "array";
    example?: JSONArray,
    description?:string
    
})
export type ComplexObject = {
    name:string
    required?:boolean
    mode:"oneOf"|"anyOf"
    type: (SimpleObject|ComplexObject|QueryParameter<SWAGGER|SWAGGER_TYPE>|QueryParameterExt<SWAGGER|SWAGGER_TYPE>)[]
    description?:string
}
export type ELEMENT_TYPE<U extends SWAGGER_ELEM|SWAGGER=SWAGGER>=QueryParameterExt<U|SWAGGER_TYPE,any>|QueryParameter<U|SWAGGER_TYPE,any>
export type AllObject<U extends SWAGGER_ELEM|SWAGGER=SWAGGER> = ComplexObject|SimpleObject|ELEMENT_TYPE<U>;

export interface WebEndPoint
    <HEADER extends KeyValuePair<element_type|null>|undefined=undefined,
    PARAMS extends KeyValuePair<element_type|null>|undefined=undefined,
    QUERY extends KeyValuePair<(null|element_type)[]|element_type|null>|undefined=undefined,BODY extends BODY_TYPE=BODY_TYPE,USER=any
> {
    header:HEADER,param:PARAMS,query: QUERY, body?:BODY, user?:USER|null
}


export type CB<HEADER extends KeyValuePair<element_type|null> ,
PARAMS extends KeyValuePair<element_type|null>|undefined,
QUERY extends KeyValuePair<(null|element_type)[]|element_type|null>|undefined ,BODY extends BODY_TYPE,USER=any>=
(p:WebEndPoint<HEADER,PARAMS,QUERY,BODY,USER>)=>Promise<string|JSONObject|JSONArray|undefined>

export type EndPoint<HEADER extends KeyValuePair<element_type|null>=KeyValuePair<element_type|null> ,
PARAMS extends KeyValuePair<element_type|null>=KeyValuePair<element_type|null>,BODY extends BODY_TYPE=BODY_TYPE,
QUERY extends KeyValuePair<(null|element_type)[]|element_type|null>=KeyValuePair<(null|element_type)[]|element_type|null>> = {
    tag?:string
    url:string,
    operationId?:string
    method:METHOD,
    description?:string
    deprecated:boolean,
    cookie?:QueryParameter<SWAGGER_ELEM|SWAGGER_TYPE>[],
    param?:QueryParameter<SWAGGER_ELEM|SWAGGER_TYPE>[],
    header?:QueryParameter<SWAGGER_ELEM|SWAGGER_TYPE>[],
    query?:ELEMENT_TYPE[],
    body?:ComplexObject|SimpleObject,
    summary?:string
    callback:CB<HEADER,PARAMS,QUERY,BODY>,
    className:string, funcName:string,useForm?:boolean,
    response: {[
        key in typeof VALID_CODE[number]
    ]?: [ KeyValuePair< {description?:string,response:string|AllObject<SWAGGER_ELEM>}>, string|null]},
    protection?:string[]
}

export type EndPoints =  KeyValuePair<{
    [key in METHOD]?:EndPoint
}> ;
export type RESPONSE = {code:number,header?:string,content:string|AllObject<SWAGGER_ELEM>};
//#endregion

//#region INTERNAL
export const VALID_CODE =  ["200","204","404","403","401","500"] as const;
export const METHOD_CONST = ["get","post","delete","patch","put"] as const
export type METHOD = typeof METHOD_CONST[number]

//const opt = { header, query, param, body: request.body } ;
function Flatten(body: SimpleObject|ComplexObject, key:string|null):SimpleObject{
    if(isComplexModel(body))throw new Error("joint model cannot be flatten")
    if(body.type==="array")throw new Error("cannot flatten array");
    const y = Object.entries(body.subType||{}).reduce((x:KeyValuePair<ELEMENT_TYPE>,y)=>{
        if(isComplexModel(y[1]))throw new Error("joint model cannot be flattened");
        if(isSimpleModel(y[1])){
            return Object.assign(x, Flatten(y[1],key?`${key}.${y[0]}`:y[0]).subType);
        }
        x[key===null?y[0]:`${key}.${y[0]}`]=y[1];
        return x;
    },{})
    const temp = Object.assign({}, body);
    
    temp.subType = y;
    temp.name = body.name
    return temp;
}
function toType(obj:any):typeof SwaggerType[number]|"array"|"object"{
    if(Array.isArray(obj))return "array";
    if(isElement(obj)){
        switch(typeof(obj)){
            case "bigint":return "integer"
            case "boolean":return "boolean";
            case "number":return "number";
            case "string":return "string";
        }
    }

    return "object"
}
function getEndPoint(target: {_endpoints?:EndPoints},key:string, descriptor: PropertyDescriptor){
    const m:[METHOD,string]|undefined = descriptor.value["meta"];
    if(!m)throw new Error("End point is not defined");
    const [method,url] = m;
    const ep = target._endpoints?.[key+"@"+url]?.[method];
    if(!ep)throw new Error(`end point <${method}> ${url} is not defined`)
        return ep;   
}
function setElemParams<U extends SWAGGER_ELEM|SWAGGER_TYPE>(name:string, type:U,callback: (ep:EndPoint, param: QueryParameter<U,any>)=>void, meta?:{ opts?:element_type[], desc?:string, required?:boolean} ){
    return function (target: {_endpoints?:EndPoints}, propertyKey: string, descriptor: PropertyDescriptor) {
        const ep = getEndPoint(target,propertyKey,descriptor);    
        callback(ep,{name, type, description: meta?.desc, required: meta?.required,enum: meta?.opts });
    };
}
function setComponent(model:AllObject,expand:boolean, useForm:boolean, schema?:(name:string,model:SimpleObject)=>void):any{
    switch(model.mode){
        case "anyOf":
        case "oneOf": return {
            type:"object",
            [model.mode]:model.type.map(x=>setComponent(x,expand,useForm,schema))
        } 
        default: {
            const tt = typeof model.type==="string"?model.type:model.type.type;
            switch(tt){
                case "array":
                    if( !expand  && model.name?.length && schema){
                        schema(model.name, model as SimpleObject);
                        return {$ref: `#/components/schemas/${model.name}`}
                    }else {
                        if(model.name?.length && schema){
                            schema(model.name, model as SimpleObject);
                        }
                        return {
                            type:"object",
                            properties: setProps((model as SimpleObject).subType||{},expand, useForm,schema),
                        }
                    }
                case "object":{
                    

                     if( !expand  && model.name?.length && schema){
                        schema(model.name, model as SimpleObject);
                        return {$ref: `#/components/schemas/${model.name}`,example:{}}
                    }
                    if((model as SimpleObject).subType){
                        
                        if(model.name?.length && schema){
                            schema(model.name, model as SimpleObject);
                        }
                        return {
                            type:model.type,
                            properties: setProps((model as SimpleObject).subType||{},expand, useForm,schema)
                        }
                    }else{
                        return {$ref: `#/components/schemas/${model.name}`}
                    }
                }
                case "strarray": return {type:"array",items: { type: typeof model.subType==="string" ? {type: model.subType} : model.subType , enum:(model as QueryParameterExt<any,any>).enum, required:model.required, example:model.example, description:model.description }};
                default:{
                    const xm  = model as  QueryParameter<any>|undefined;
                    if(xm){
                        return Object.assign(typeof model.type==="string"?{type:model.type}:model.type,{
                            description:model.description, required:!!model.required, enum: xm.enum, example:xm.example,aa:1
                        });
                    }throw new Error("uncaught exception");
                }
            }
        }
    }

    return "";
}
function setProps(config:KeyValuePair<AllObject>,expand:boolean,useForm:boolean, schema?:(n:string,o:SimpleObject)=>void){
    return Object.entries(config).reduce((p:any,x)=>{
        if(isComplexModel(x[1])){
            p[x[0]]= setComponent(x[1],expand,useForm,schema);
            return p;
        }
        const temp = x[1];
        switch(temp.type){
            case "array":  p[x[0]]= {type:"array", items: setComponent(temp,expand,useForm,schema)};return p;
            case "object": p[x[0]]= setComponent(x[1],expand,useForm,schema);return p;
            case "strarray": p[x[0]]= {
                type:"array", items: {type: x[1].subType}
            };return p;
            default: p[x[0]]=typeof temp.type==="string" ? {type: temp.type} : temp.type;
            p[x[0]].enum = temp.enum
        }
        return p;
},{})
}

function drawExample(obj?:AllObject){
    if(!obj)return {};
    
    switch(obj.mode){
        case "anyOf":
        case "oneOf": return drawExample(obj.type[0]);
    }
    if(obj.example) return obj.example
    switch(obj.type){
        case "string":{
            let txt = obj.enum?.[0] || "string";
            if(obj.required)txt = txt + " ?"
            return obj.example || txt;
        }
        case "boolean":return !!obj.required;
        case "integer":
        case "number": return obj.required ? 1:0;
        case "strarray": return ["string"];
        case "file":return obj.example || (obj.required ? "string": "string?");
        case "object": return obj.example ? obj.example : Object.entries(obj.subType||{}).reduce((x:any,y)=>{
            x[y[0]]=drawExample(y[1]);
            return x;
        },{})
        case "array": return obj.example ? obj.example : [Object.entries(obj.subType||{}).reduce((x:any,y)=>{
            x[y[0]]=drawExample(y[1]);
            return x;
        },{})];
        
    }
    
    const ty = typeof obj.type==="string"?{type:obj.type} as SWAGGER_TYPE_STR:obj.type;
    switch(ty.type){
        case "string": return ty.format==="date-time"?new Date().toISOString(): (obj.required ? "string": "string?")
        case "integer":
        case "number":return 0;
        
    }
    return {};
}

//#endregion



export function HasFile(model:AllObject):boolean{
    if(isComplexModel(model)){
        return model.type.reduce((p:boolean,c)=>p || HasFile(c),false);
    }
    if(isSimpleModel(model)){
        return Object.values(model.subType||{}).reduce((p:boolean,c)=>p || HasFile(c),false);
    }
    const t = typeof model.type==="string"?model.type:model.type.type;
    return t==="file";
}
export function HasComplex(model:AllObject):boolean{
    if(isComplexModel(model)){
        return true;
    }
    if(isSimpleModel(model)){
        return Object.values(model.subType||{}).reduce((p:boolean,c)=>p || HasComplex(c),false);
    }
    return false;
}
export function isComplexModel(obj:AllObject) : obj is ComplexObject{
    return obj.mode==="anyOf" || obj.mode==="oneOf";
}
export function isSimpleModel(obj:AllObject) : obj is SimpleObject{
    if(isComplexModel(obj))return false;
    return obj.type==="array" || obj.type==="object";
}
export function FromObject(name:string, obj:any):AllObject<SWAGGER_ELEM>{
    if(name.length===0)name=randomUUID();
    if(isElement(obj)){
       const u:any=toType(obj) ;//as typeof SwaggerElemType[number];
       if(u==="object"){
        return {name, type:{type:"string", format: "date-time"},required: false,example:obj as any} ;
       }
       const k:QueryParameter<SWAGGER_ELEM,any>= {
           name: name,
           type: u,
           required:false,
           example: obj as any
       }
       return k;
   }
   if(Array.isArray(obj)){
       const itm = obj.filter(x=>x!==null && x!==undefined)[0]
       if(itm===undefined)return {
           name: name,
           type:  "strarray",
           subType:"string",
           mode:undefined
       }
       let u = toType( obj[0]);
       if(u==="array")throw new Error("nested array not supported");
       if(u==="file")u="string";

       function temp():ELEMENT_TYPE|SimpleObject{
           const ut=typeof itm
           switch(ut){
               case "bigint": return {name, mode:"",type:"integer"}
               case "number":
               case "string":
               case "boolean":return {name,mode:"", type:ut}
               case "object":
                   if(itm instanceof Date){
                        return {name,mode:"", type:{type:"string","format":"date-time"}};
                   }
                   return {name,mode:"", type:ut, example: itm, subType: 
                       Object.entries(itm).reduce((p:KeyValuePair<AllObject>,c)=>{
                           p[c[0]] = FromObject("",c[1]);
                           return p;
                       },{})
                   }
               default: throw new Error("undetected type");
           }
       }
       const x=temp();
       if(x.type==="object"){
           return {
               type:"array",mode:"", subType: x.subType, name, example: obj
           }
       }
       const m:QueryParameterExt<any,any>={
           type:"strarray",mode:"",name:"",subType: x, example: obj as any
       }
       return m;


   }

   const y =Object.entries(obj).reduce((p:KeyValuePair<AllObject>,c)=>{
       p[c[0]] = FromObject(c[0],c[1]);
       return p
   },{})


   return {
       name,
       mode:"",
       type: "object" ,
       subType: y,
       example: obj
   }
}
export function cookie<U extends SWAGGER_ELEM|SWAGGER_TYPE="string">(name:string, type:U, meta?:{   desc?:string,  required?:boolean}){
    return setElemParams<U>(name,type,(ep,param)=>{
        ep.cookie = ep.cookie||[];
        ep.cookie.push(param);
    },meta)
}

export function header<U extends SWAGGER_ELEM|SWAGGER_TYPE="string">(name:string, type:U, meta?:{   desc?:string,  required?:boolean}){
    return setElemParams<U>(name,type,(ep,param)=>{
        ep.header = ep.header||[];
        ep.header.push(param);
    },meta)
}
export function param(name:string, type:SWAGGER_ELEM|SWAGGER_TYPE="string", meta?:{ opts?:element_type[],  desc?:string,  required?:boolean}){
    const y = setElemParams(name,type,(ep,param)=>{
        ep.param=ep.param||[];
        ep.param.push(param);
    },meta);
    return y;
}
export function query<T extends {_endpoints?:EndPoints,id:()=>string},TYPE extends SWAGGER_TYPE|SWAGGER_ELEM, SUBU extends SWAGGER_TYPE|SWAGGER_ELEM="string",
    EN=SUBU extends SWAGGER_STR_TYPES?string[]:SUBU extends SWAGGER_NUM_TYPES?number[]:undefined,
    MEN=TYPE extends SWAGGER_STR_TYPES?string[]:TYPE extends SWAGGER_NUM_TYPES?number[]:undefined,
    OPT=TYPE extends "strarray" ? EN : MEN
 >(name:string, type:TYPE|"strarray",meta?:{ options?:OPT|((t:T)=>OPT),  desc?:string|((t:T)=>string), required?:boolean,subtype?:SUBU}){
    if(type==="strarray"){
        if(!meta)throw new Error("Query parameter require subtype for str_array main type")
        const cmeta=meta
        return function (target: T, propertyKey: string, descriptor: PropertyDescriptor) {
            const ep = getEndPoint(target,propertyKey,descriptor);
            ep.query=ep.query||[];
            const opt:any = cmeta.options;
            const Q:QueryParameterExt<any,any> = {
                name,
                type: "strarray",
                description : typeof cmeta.desc==="function"?cmeta.desc(target):cmeta.desc,
                enum: typeof opt==="function"?opt(target):opt,
                required: meta?.required ,
                mode:"",
                subType: cmeta.subtype
            }
            ep.query.push(Q)
        }        
    }else{
        return setElemParams(name,type,(ep,param)=>{
            param.enum = meta?.options as any;
            ep.query=ep.query||[];
            ep.query.push(param);
        })
    }
}
export function response(code:typeof VALID_CODE[number],response: string|AllObject<SWAGGER_ELEM>, description?:string, header?:string ){
    return function (target: {_endpoints?:EndPoints}, propertyKey: string, descriptor: PropertyDescriptor) {
        const ep = getEndPoint(target,propertyKey,descriptor);
        const e2= ep.response[code]
        if(!e2) return;
        
        const msg=e2[1];
        e2[0]=e2[0]||{};
        const isText = typeof response==="string"
        const h = isText ? "text/plain" : "application/json"
        const e1 = e2[0][h];
        
        
        if(e1){
            const rep=e1.response
            if(typeof rep==="string"){
                e1.response=response;
            }else{
                if(rep.mode==="oneOf" || rep.mode==="anyOf"){
                    rep.type.push(rep);
                }
            }
            e1.description =e1.description || description;
        }else{
            e2[0][h]={response: response, description}
        }
        ep.response[code]=e2;
    };
}
export function body(data: ComplexObject|SimpleObject){
    return function (target: {_endpoints?:EndPoints}, propertyKey: string, descriptor: PropertyDescriptor) {
        const ep = getEndPoint(target,propertyKey,descriptor);
        if(ep.body) throw new Error("form object only accept 1 type of body");
        if(ep.method==="get")throw new Error("body not applicable for get commands");
        ep.body = data;
    };
}
export function endPoint<T extends {_endpoints?:EndPoints,id:()=>string}>(method:METHOD, url: string, meta?:{
    tag?:string|((parent:T)=>string), opId?:string, description?:string|((parent:T)=>string), summary?:string|((parent:T)=>string), protection?:string[]|string,deprecated?:boolean
} ){
    return function (target:T, propertyKey: string, descriptor: PropertyDescriptor) {
        target._endpoints= target._endpoints||{};
        if(target._endpoints[propertyKey+"@"+url]?.[method])throw new Error(`end point <${method}> ${url} is already defined`)

        const label = url.split("/").filter(x=>x.length);
        if(label.length===0)label.push("default");
        const {description, tag, summary} = meta||{};
        
        target._endpoints[propertyKey+"@"+url] = target._endpoints[url]||{};
        target._endpoints[propertyKey+"@"+url][method] = {
            deprecated: !!meta?.deprecated,
            className:target.id(), funcName: propertyKey, protection: typeof meta?.protection==="string"?[meta.protection]:meta?.protection,
            url, method, description:typeof description==="function"?description(target):description, response:{}, callback : descriptor.value, operationId:`${target.id()}@${propertyKey}`, summary:typeof summary==="function"?summary(target):summary, tag: typeof meta?.tag==="function"?meta.tag(target): meta?.tag
        }
        descriptor.value["meta"] = [method, url];
    };
}



export class SwaggerManager{ 
    private allReferenceSchema: KeyValuePair<SimpleObject> = {};
    private endPoint:KeyValuePair<EndPoint[]> = {};

    addEndPoint(root:string,...ep:EndPoint[]){
        let prev=true;
        ep.forEach(x=>{
            
            let k2 = root+x.url;
            const PARAM:QueryParameter<any,any>[] = x.param ? JSON.parse(JSON.stringify(x.param)) : null;
            let CPARAM:QueryParameter<any,any>[] = PARAM?.filter(x=>x.required)||[];
            let NP : QueryParameter<any,any>[] = PARAM?.filter(x=>!x.required)||[];
            let fixed = "";
            const u1 = (PARAM||[]).map(x=>{
                const req = !!x.required===undefined;
                if(prev===false && req) throw new Error("optional parameter need to be at the back");
                prev = req;
                return `{${x.name}}`
            });

            let ind = 1;
            while(true){
                const clone:EndPoint<any> = JSON.parse(JSON.stringify(x));
                let id = k2+ ((u1.length)?`/${CPARAM.map(x=>`{${x.name}}`).join("/")}`:"");
                if(id.endsWith("/"))id=id.substring(0,id.length-1);
                this.endPoint[id] = this.endPoint[id]||[];
                clone.operationId = clone.operationId+"."+ind++;
                clone.param = CPARAM.map(x=>{x.required=true; return x;});
                this.endPoint[id].push(clone);
                const u = NP.pop();
                if(!u)break;
                u && CPARAM.push(u);
            }
            

        
        })
    }
    getSwaggerContent(config1?:Partial<SwaggerMeta>, tagLabel?:KeyValuePair<string>){
        tagLabel=tagLabel||{};
        const info = Object.assign({},DefaultSwaggerHeader.info, config1?.info);
        const config = Object.assign({},DefaultSwaggerHeader,config1||{});
        config.info = info;
        const self=this;
        function addSchema(name:string,model:SimpleObject|null){
            if(model && self.allReferenceSchema[name]===undefined){
                self.allReferenceSchema[name]=model;
            }
        }
        const eps = this.endPoint
        const tags:{name:string,description?:string }[] = [];
        const paths = Object.entries(eps).reduce((p:KeyValuePair<KeyValuePair<any>>,c)=>{
            
            p[c[0]] = c[1].reduce((x:KeyValuePair<any>,y)=>{
                
                if(y.tag && !tags.find(c=>c.name===y.tag)){
                    tags.push({
                        name: y.tag, description: (tagLabel||{})[y.tag]
                    });
                }
            
                let bb = y.body;
                
                const df =y.body ? HasFile(y.body) : false;
                if(y.body){
                    const sim = isSimpleModel(y.body);
                    bb = df && sim && (y.body as SimpleObject).subType ? Flatten(y.body,null) : y.body

                }
                const u : any  = {
                    operationId : y.operationId || randomUUID(),
                    description : y.description, summary:y.summary , deprecated:y.deprecated,
                }
                if(bb){
                    const sc = setComponent(bb,false,true, addSchema);
                    u.requestBody = {
                        content:{
                            [df?"multipart/form-data":"application/json"]:{
                                schema: sc,
                                example: drawExample(bb)
                            }
                        }
                    }
                }
                u.parameters =[... (y.param||[]).map(x=>({
                        name: x.name, in: "path", description: x.description, required: !!x.required, allowEmptyValue:!!x.required, schema: typeof x.type==="string"? {
                            type:x.type,  enum: x.enum}: x.type
                    })),...(y.query||[]).map(x=>({
                        name: x.name, in: "query", description: x.description, required: !!x.required, allowEmptyValue:!!x.required, 
                        schema: x.type==="strarray" ? {
                            type: "array", items: typeof x.subType==="string"? {type: x.subType, enum: x.enum } : x
                        }: (typeof x.type==="string" ? {type: x.type,enum:x.enum } :x.type),
                        
                    })),...(y.header||[]).map(x=>({
                        name: x.name, in: "header", description: x.description, required: !!x.required, enum: x.enum,allowEmptyValue:!!x.required, 
                        schema: (typeof x.type==="string" ? {type: x.type } : x.type),
                    }))
                ];
                //#region RESPONSE
                u.responses = Object.entries(y.response).reduce((p:KeyValuePair<any>,c:[string,[KeyValuePair<{description?:string,response:string|AllObject<SWAGGER_ELEM>}>,string|null]])=>{
                    const ret = {
                        description:c[1]?.[1],
                        content:Object.entries(c[1]?.[0]||{}).reduce((p:KeyValuePair<any>,c)=>{
                            const y=c[1];
                            p[c[0]]={
                                description: c[1].description
                            }
                            if(typeof c[1].response==="string"){
                                p[c[0]] = Object.assign(p[c[0]],{
                                    example:c[1].response
                                })
                            }else{
                                const mde = c[1].response;
                                if(isComplexModel(mde) ){
                                    p[c[0]].schema  = setComponent(mde,false,false, addSchema);
                                    p[c[0]].example = drawExample(mde);
                                    return p;
                                }else{
                                    const u = mde;
                                    if(u.type!=="array" && u.type!=="object"){
                                        if(  u.type==="strarray"){
                                            p[c[0]] = Object.assign(p[c[0]],{
                                                schema:{ type:"array", items: u.subType},
                                                example: u.example
                                            })
                                        }else{
                                            p[c[0]] .schema ={type: u.type}
                                        }
                                    }else{
                                        const y = u.type==="array"?{
                                            type: "array",
                                            items : setComponent(u,false,false, addSchema)
                                            ,example:drawExample(mde)
                                        }: setComponent(u,false,false, addSchema);  
                                        p[c[0]] = Object.assign(p[c[0]],{schema:y, example: drawExample(mde)}) ;
                                    }
                                    return p;
                                }
                            }
                            return p;
                        },{})
                    }
                    p[c[0]]=ret;
                    return p;
                },{})

                u.responses["500"]=u.responses["500"]||{
                    $ref:`#/components/responses/UnknownError`
                }
                u.responses["200"]=u.responses["200"]||{
                    description:"Function executed successfully",
                }
                u.responses["401"]=u.responses["401"]||{
                    description:"unauthorized",
                    content:{
                        "text/plain":{
                            example:"unauthorized"
                        }
                    }
                }
                u.responses["404"]=u.responses["404"]||{
                    description:"page not found",
                    content:{
                        "text/plain":{
                            example:"page not found"
                        }
                    }
                }
                if(y.tag){
                    u.tags = [y.tag]
                    delete tagLabel[y.tag];
                }
                //#endregion
                x[y.method]= u;
                return x;
            },p[c[0]]||{});

            return p;
        },{});
        tags.push(...Object.entries(tagLabel).map<{name:string,description?:string}>(c=>({name:c[0],description:""})));
        const t= Object.assign({}, config, {tags: tags},{ paths: paths,
            components :{
                responses:{} as any,
                schemas:Object.entries(this.allReferenceSchema).reduce((s:KeyValuePair<KeyValuePair<any>>,ch)=>{
                s[ch[0]] =setComponent(ch[1],true,HasFile(ch[1]));
                return s;
            },{
                
            })}
        });
        const yy = t.components.responses||{};
    
        yy["UnknownError"]={
                description:"Application error",
                content:{
                    "application/json":{
                        schema:{
                            type:"object",
                            properties:{
                                code:{type:"integer"},
                                message:{type:"string"}
                            }
                        },example: {
                            code:500, message:"application error"
                        }
                    }
                }
        }
        t.components.responses=yy;
        return t;
    }


}

export const DefaultSwaggerHeader: SwaggerMeta<SwaggerHeader> = {
    openapi:"3.0.1",
    info : {
        version:"1", title: "test", contact : {name:"sinwah"},
        license : {name:"license", url:"/"}
    },
    servers:undefined,
    host: "localhost",
    basePath: "/",
    schemas: ["http"],
    consumes: [],
    produces:[] 
}
