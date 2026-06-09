import {getLog, isElement, NATIVE_ELEMENT_TYPE, NATIVE_OBJECT, NGSI_LD_ATTR, NGSI_LD_ATTR_META, NGSI_V2_ATTR, NGSI_V2_ELEMENT } from "@rmf/sharedlibrary";
import yaml from "js-yaml"
import { _MATCHING_O, FuncParam } from "../defiition";

const log = getLog();

const errConst =undefined;//{type:"None",value:""}

function getDate(v:NATIVE_ELEMENT_TYPE,throwError:boolean){
    if(v instanceof Date)return v;
    if(typeof v==="string" || typeof v==="number")return new Date(v);
    if(throwError)throw new Error("not valid date");
    return null;
}

function getNumber(v:NATIVE_ELEMENT_TYPE,throwError:boolean,isInt=false):number|null {
    if(typeof v==="number")return isInt ? Math.floor(v):v;
    if(typeof v==="string"){
        const u =(isInt?parseInt: parseFloat)(v) ;
        if(isNaN(u)) {
            if(throwError)throw new Error("invalid number");
            return null;
        }
        return u;
    }
    if(throwError)throw new Error("invalid number");
    return null;
}
function getCoord(v:NATIVE_ELEMENT_TYPE, throwError:boolean):[number,number]|null {
    if(Array.isArray(v) && v.length===2){
        const n =  [ getNumber(v[0],throwError),getNumber(v[1],throwError)];
        if(n[0]!==null && n[1]!==null) return n as [number,number];
        if(throwError)throw new Error("invalid coordinate");
        return null;
    }else{
        try{
            if(typeof v==="string"){
                return  getCoord(JSON.parse(v), throwError) 
            }
            if(throwError)throw new Error("invalid line");
            return null;
        }catch(ex){
            log.warn("unable to convert geo:point");
            return null;
        }
    }
}
function getLine(v:NATIVE_ELEMENT_TYPE, throwError:boolean):[number,number][]|null {
    if(Array.isArray(v)){
        const u =v.map(u=>getCoord(u,throwError));
        if(u.filter(x=>x===null).length){
            if(throwError)throw new Error("invalid line");
            return null;
        }
        return u as [number,number][];
    }else{
        try{
            if( typeof v==="string" ){
                return  getLine(JSON.parse(v),throwError) 
            } 
            if(throwError)throw new Error("invalid line");
            return null;
        }catch(ex){
            if(throwError)throw new Error("invalid line");
            return null;
        }
    }
}
function getMultiLine(v:NATIVE_ELEMENT_TYPE, throwError:boolean):[number,number][][]|null {
    if(Array.isArray(v)){
        const u =v.map(u=>getLine(u,throwError));
        if(u.filter(x=>x===null).length){
            if(throwError)throw new Error("invalid polygon");
            return null;
        }
        return u as [number,number][][];
    }else{
        try{
            if( typeof v==="string" ){
                return getMultiLine(JSON.parse(v),throwError);
            } 
            if(throwError)throw new Error("invalid polygon");
            return null;
        }catch(ex){
            log.warn("unable to convert geo:polygon");
            return null;
        }
    }
}

export function getNativeType(v:NATIVE_ELEMENT_TYPE):"string"|"integer"|"number"|"date"|"array"|"object"|"boolean"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine"{
    switch(typeof(v)){
        case "string":return "string";
        case "bigint":return "integer";
        case "number":return "number";
        case "boolean":return "boolean";
        case "object":{
            if(v instanceof Date)return "date"
            if(Array.isArray(v))return "array"
            return "object"
        }
        default:throw new Error("invalid element");
    }
}
export function getV2Type(v:NATIVE_ELEMENT_TYPE):NGSI_V2_ATTR["type"] {
    switch(typeof(v)){
        case "string":return "Text"
        case "bigint":return "Number"
        case "number":return "Number"
        case "boolean":return "Boolean"
        case "object":{
            if(v instanceof Date)return "DateTime"
            if(Array.isArray(v))return "List"
            return "StructuredValue";
        }
        default:throw new Error("invalid element");
    }
    return "Null";
}

export function v2Ld(v:NGSI_V2_ATTR):NGSI_LD_ATTR_META{
    const meta=Object.entries(v.metadata||{}).reduce((p:KeyValuePair<serializable>,c)=>{
        if(isElement(c[1])){
            p[c[0]]=c[1];
        }else{
            const d=c[1];
            if(d.type!=="Null")p[c[0]]=d.value;
        }
        return p;
    },{})

    switch(v.type){
        case "Text": if(v.value.startsWith("urn:"))return Object.assign(meta, {type:"Relationship",value:`${v.value}`});
        case "Number":
        case "Boolean":return  Object.assign(meta,{type:"Property",value: v.value});
        case "DateTime":return  Object.assign(meta,{type:"Property",value:{"@type":"DateTime","@value":v.value}});
        case "LineString":
        case "MultiLineString":
        case "MultiPoint":
        case "MultiPolygon":
        case "Point":
        case "Polygon":return  Object.assign(meta,{type:"GeoProperty",value:v});
        case "geo:json":
        case "geo:line":
        case "geo:point":
        case "geo:polygon":
        case "geo:box":
            return  Object.assign(meta,{type:"GeoProperty",value:v.value})
    }

    return  Object.assign(meta, {type:"Property",value: {"@type":"NULL","@value":""}});
}

export function getV2(v:NATIVE_ELEMENT_TYPE, type:"string"|"integer"|"number"|"date"|"array"|"object"|"boolean"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine"|undefined, throwError=false ):NGSI_V2_ATTR{
    if(v===null)return {type:"Null"}
    type=type||getNativeType(v);
    switch(type){
        case "string":return {type:"Text",value:v?`${v}`:""};
        case "boolean":return {type:"Boolean", value:!!v};
        case "number":
        case "integer":{
            const u = getNumber(v, throwError, type==="integer");
            return u ? {type:"Number",value: u } : {type:"Null"}
        }
        case "object": {
            return {type:"StructuredValue",value:  typeof v!=="object" || (v instanceof Date || Array.isArray(v))?{}:v}
        }
        case "geoPoint":{
            const u = getCoord(v,throwError);
            return u ?  {type:"geo:point", value:{type:"Point",coordinates:u}} : {type:"Null"};
        }
        case "getMultiPt":
        case "geoLine":{
            const u = getLine(v,throwError);
            return u ?  {type:"geo:line", value:{type:type==="getMultiPt"?"LineString":"MultiPoint",coordinates:u}} : {type:"Null"};
        }
        case "geoPoly":
        case "geoMultiLine":{
            const u = getMultiLine(v,throwError);
            return u ?  {type:"geo:json", value:{type:type==="geoMultiLine"?"MultiLineString":"Polygon",coordinates:u}} : {type:"Null"};
        }
        case "array":{
            if(!Array.isArray(v)){
                if(throwError)throw new Error("object not array")
                return {type:"List",value:[]};
            }
            const u = v.map<serializable|NATIVE_OBJECT>(x=>x instanceof Date ? x.toISOString() : x) as serializable[] | NATIVE_OBJECT[]
            return {type:"List",value: u}
        } 
        case "date":{
                const u = getDate(v,throwError);
                if(u)return {type:"DateTime", value:u.toISOString()}
                if(throwError)throw new Error("object not date")
                return {type:"Null"};
            }
        default: return {type:"Null"};
            
    }
}
export function getRaw(v:NATIVE_ELEMENT_TYPE, type:"string"|"integer"|"number"|"date"|"array"|"object"|"boolean"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine", throwError=false):[number,number][] | [number,number][][] |  NATIVE_ELEMENT_TYPE|null{
    if(v===null)return null;
    switch(type){
        case "string":return v?`${v}`:"";
        case "boolean":return !!v;
        case "integer":
        case "number":return getNumber(v,throwError,type==="integer") ;
        case "object": return typeof v==="object" && !(v instanceof Date) && !(Array.isArray(v)) ? v:{};
        case "array":return Array.isArray(v) ? v : [];
        case "date":return getDate(v,throwError);
        case "geoPoint": return getCoord(v,throwError);
        case "geoLine":
        case "getMultiPt":return getLine(v,throwError);
        case "geoPoly":
        case "geoMultiLine": return getMultiLine(v,throwError);
        default:return null;
    }
}
export function getLD(v:NATIVE_ELEMENT_TYPE, type:"string"|"integer"|"number"|"date"|"array"|"object"|"boolean"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine"|undefined, throwError=false):NGSI_LD_ATTR{
    const NULL={type:"Property",value: {"@type":"NULL","@value":""}} as const
    if(v===null)return NULL;
    type=type||getNativeType(v);
    switch(type){
        case "string":return {type:"Property",value:v?`${v}`:""};
        case "boolean":return {type:"Property",value:!!v};
        case "integer":
        case "number":{
            const u = getNumber(v,throwError, type==="integer");
            return u===null ?  NULL: {type:"Property",value:u};
        }
        case "object":return {type:"Property",value:  typeof v!=="object" || (v instanceof Date || Array.isArray(v))?{}:v};
        case "array": if(!Array.isArray(v)){
                if(throwError)throw new Error("object not array")
                return {type:"Property",value:[]};
            }
            const u = v.map<serializable|NATIVE_OBJECT>(x=>x instanceof Date ? x.toISOString() : x) as serializable[] | NATIVE_OBJECT[]
            return {type:"Property",value: u}
        case "geoPoint":{
            const u = getCoord(v,throwError);
            return u ? {type:"GeoProperty", value:  {type:"Point",coordinates:u}} : NULL
        }
        case "getMultiPt":
        case "geoLine":{
            const u = getLine(v,throwError);
            return u ? {type:"GeoProperty", value:  {type:type==="getMultiPt"?"MultiPoint":"LineString",coordinates:u}} : NULL
        }
        case "geoPoly":
        case "geoMultiLine":{
            const u = getMultiLine(v,throwError);
            return u ? {type:"GeoProperty", value:{type:type==="geoMultiLine"?"MultiLineString":"Polygon",coordinates:u}} : NULL
        }
        case "date":{
            const u = getDate(v,throwError);
            return u ? {type:"Property",value : {"@type":"DateTime","@value":u }} : NULL
        }
        default:
            return NULL;
    }
}

export function UpdateModel(m:KeyValuePair<_MATCHING_O>, row: NATIVE_ELEMENT_TYPE,mode:"v2"|"ld"|"raw"="raw", root:boolean=true){
    let func=mode==="v2"?getV2:(mode==="ld"?getLD:getRaw);
    const NULL={type:"Property",value: {"@type":"NULL","@value":""}} as const
    //const NULL=mode==="ld"?"":null
    const nullConst=mode==="v2"?{type:"Null"}:(mode==="ld"?{type:"Property",value:NULL}:null) as NGSI_LD_ATTR|NGSI_V2_ATTR|NATIVE_ELEMENT_TYPE;
    return Object.entries(m).reduce((p:KeyValuePair<any>,c)=>{
        try{
            if(c[1].info===null){
                if(nullConst!==undefined)p[c[0]]=nullConst;
                return p;
            } 
            switch(typeof c[1].info){
                case "function": try{
                    const a= c[1].info(row, FuncParam.inst);
                    const b=a===null ? nullConst:a;
                    if(b!==undefined)p[c[0]] = b;
                }catch(ex){
                    if(errConst!==undefined)p[c[0]]=errConst;
                }break;
                default: p[c[0]]=UpdateModel(c[1].info,row, mode, false);
            }
            if(root && (c[0]==="id" || c[0]==="type"))return p;
            if(mode==="v2"){
                const x = Object.entries(c[1].meta).map<[string,string|number|Date|boolean|null]>(x=>{
                    return [x[0],x[1](row,FuncParam.inst)];
                })
                if(x.length){
                    p[c[0]] =Object.assign( { metadata: x.reduce((p:any,c)=>{
                        const a=c[1];
                        const b=a===null?nullConst:a;
                        if(b!==undefined)p[c[0]] = b;
                        return p;
                    },{})},  func(p[c[0]],c[1].type));
                }else{
                    p[c[0]] = func(p[c[0]],c[1].type);
                    return p;
                }
            }
            if(mode==="ld"){
                const x = Object.entries(c[1].meta).map<[string,string|number|Date|boolean|null]>(x=>{
                    return [x[0],x[1](row,FuncParam.inst)];
                })
                p[c[0]] =x.reduce((p:any,c)=>{
                    const a=c[1];
                    const b=a===null?nullConst:a;
                    if(b!==undefined)p[c[0]] = b;
                    return p;
                },func(p[c[0]],c[1].type));
                return p;
            }
            return p;
        }catch(ex){
            console.log(c);
            console.log(ex);
            throw ex;
        }
    },{})
}
export function isValidSmartDataModel(str:string):boolean|string{
    try{
        const x:any = yaml.load(str)
        const keys = Object.keys(x);
        if(keys.length!==1 || typeof keys[0]!=="string")return false;
        const props = x[keys[0]].properties;
        if(typeof props!=="object")return false;
        if(Array.isArray(props))return false;
        const _p:{[key:string]:{type?:string}} = props;
        const ok= Object.entries(_p).reduce((p,c:[string,{type?:string}])=>p && !!c[1].type,true)
        return ok || "type is not defined in all data models";
    }catch(ex){
        return false; 
    }
}
export function sending(data : JSONArray,context:string[], path:string,pipeline?:string, stack:number=0){
    return new Promise<void>(Res=>{
        const _temp = data.splice(0,data.length);
        if(_temp.length===0)return Res();
        new Promise<void>((res,rej)=>{
            const temp = pipeline ? _temp : _temp.filter((x:any)=>typeof x==="object" && typeof x["type"]==="string");
            if(temp.length!==_temp.length)log.warn("Some data from are filtered");

            if(pipeline){
                const url = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/context/pipedb`;
                log.debug("emitting data  (",temp.length,`) to ${url}`);
                if(temp.length===0)return res();
                
                fetch(url,{
                    method:"post", body: JSON.stringify( {pipeline,data: temp,context:context||[],servicePath:path}),
                    headers:{"Content-Type": "application/json"}
                }).then(e=>{
                    if(e.status===200)return res();
                    log.error("unable to emit event",e);
                    rej();
                }).catch((ex)=>{
                    log.error("unable to emit event",ex);
                    rej();
                });
            }else{
                //{data:any[],servicePath?:string,modelName?:string,context?:string[]}>
                const url = `http://${process.env.HOST_RMF_PROXY}:${process.env.PORT_RMF_PROXY}/context/event`;
                //{data:any[],servicePath?:string,modelName?:string,context?:string[]}>
                fetch(url,{
                    method:"post", body: JSON.stringify( {data: temp,context:context||[],servicePath:path}),
                    headers:{"Content-Type": "application/json"}
                }).then(e=>{
                    if(Math.floor(e.status/100)===2)return res();
                    e.text().then(txt=>{
                        log.error("unable to emit event2",txt,e.status);
                        rej();
                    })
                    
                }).catch((ex)=>{
                    log.error("unable to emit event1",ex);
                    rej();
                });
            }
        }).then(()=>{
            if(stack > 10 || data.length)return Res();
            return sending(data,context,path, pipeline, stack+1).finally(()=>{
                Res();
            })
        }).catch(()=>{
            if(stack > 10 || data.length)return Res();
            return sending(data,context,path,  pipeline, stack+1).finally(()=>{
                Res();
            })
        });
    });
}