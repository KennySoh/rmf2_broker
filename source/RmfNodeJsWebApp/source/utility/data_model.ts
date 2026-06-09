import { fixType, getLog, OPTION_DIEARE } from "@rmf/sharedlibrary";
import { _MATCHING, _MATCHING_O, FUNC } from "../defiition";
import {v4} from "uuid"
const local = getLog("local");

export function getFunc(s:boolean|string|number|null, type: "string"|"number"|"date"|"boolean"|"integer"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine"|"any"):FUNC|null{
    try{
        if(s===null)return null;
        if(typeof s==="string"){
            if(s.startsWith("[") && s.endsWith("]")){
                return (data:any,FuncParam:any)=>data[s.substring(1,s.length-1)];
            }
            if(s.startsWith("=@")) {
                return new Function("data","sys", s.substring(2)) as FUNC
            }
            if(s.startsWith("=")) {
                return new Function("data","sys","return "+ s.substring(1)) as FUNC;
            }
        }    
        if(type==="date"){
            return ()=>typeof s==="boolean"?null:new Date(s).toISOString()
        }
        if(type==="boolean"){
            return ()=>!!s
        }
        return (data:any)=>s;
        
    }catch(ex){
        local.error(s);
        throw ex;
    }
}

export function ProcessYamlNode(d: OPTION_DIEARE, key:string, isNew:boolean ): _MATCHING{
    const yk = isNew? `[${key}]`:null
    switch(d.type){
        case "boolean":
        case "integer":
        case "number":return  { type: d.type, info: yk, typeName: d.type, remark:"expected return "+d.type}; 
        
        case "object":
            if(d["x-ngsi"].type==="GeoProperty"){
                const e=d as {properties:{type:{enum:string[]}}};
                switch(e.properties?.type?.enum[0]){
                    case "Point":return {
                        type:"geoPoint",typeName:"", info: "=[0,0]", remark:"expected return [number,number]"
                    }
                    case "LineString":return {
                        type:"geoLine",typeName:"",info:"=[]", remark: "expected return [number,number][]"
                    }
                    case "MultiPoint":
                        return {
                            type:"geoMultiLine",typeName:"",info:"=[]", remark: "expected return [number,number][]"
                        }
                    case "Polygon":
                        return {
                            type:"geoPoly",typeName:"",info:"=[]", remark: "expected return [number,number][][]"
                        }
                    case "MultiLineString":return {
                        type:"geoPoly",typeName:"",info:"=[]", remark: "expected return [number,number][][]"
                    }

                }
            }
            return { type: d.type, typeName: d.type, info: Object.entries(d.properties).reduce((x:KeyValuePair<_MATCHING>,y)=>{
                x[y[0]] = ProcessYamlNode(y[1],y[0],isNew) ;
                x[y[0]].type = fixType(x[y[0]].type)||x[y[0]].type
                return x;
            },{}) };
        case "array":
            if(d.items.type!=="object"){
                return { type: d.type,  typeName: d.type, subtype: d.items.type==="array"?"string": d.items.type||"string", info: yk, remark:`expected return ${d.items.type==="array"?"string":d.items.type}`};
            }
            return { typeName: undefined, type: d.type,  subtype: "object", info:  Object.entries(d.items.properties).reduce((x:KeyValuePair<_MATCHING>,y)=>{
                x[y[0]] = ProcessYamlNode(y[1],y[0],isNew);
                x[y[0]].type = fixType(x[y[0]].type)||x[y[0]].type
                return x;
            },{})}
            
        case undefined:
            const t = (d.anyOf||d.oneOf||[]).map(x=>ProcessYamlNode(x,key,isNew)) as _MATCHING[];
            const yt = (t[0].type!=="object") ? t[0].type : "string";
            if(yt==="array")return {type: "array",subtype:"string", info: null};
            return {type: yt, info: yk, typeName:yt };
        
        case "string":
        default:
            const e=d;
            if(e.format==="date-time"){
            return  { type: "date", info: yk, typeName: d.type}; 
            }
            return  { type: "string", info: yk, typeName: d.type}; 
    }
}
export function GetConfigMap(v:KeyValuePair<_MATCHING>):KeyValuePair<_MATCHING_O>{
    const mapping = Object.entries(v).reduce((p:KeyValuePair<_MATCHING_O>,cz)=>{
        p[cz[0]]= ConvertExecutableMap(cz[1]);
        return p;
    },{});
    if(!("type" in mapping)) mapping["type"]={
        type:"string",info:()=>"orion_data", typeName:undefined,meta:{}
    }
    
    if(!("id" in mapping)){
        const func = (mapping["type"].info as Function|null)?.();
         mapping["id"]={
            type:"string",info:()=>`${func()}_${v4()}`, typeName:undefined, meta:{}
        }
    }
    return mapping;
}
export function ConvertExecutableMap(d:_MATCHING):_MATCHING_O{
    const meta = Object.entries(d.meta||{}).reduce((p:KeyValuePair<FUNC>,c)=>{
        const y = getFunc(c[1],"string");
        if(y)p[c[0]]=y;
        return p;
    },{});


    switch(d.type){
        case "array":{
            switch(d.subtype){
                case "object":return { typeName: d.typeName, type:"array", subtype:"object" , info: typeof d.info==="string" ? (getFunc(d.info,"any") || ((data:any)=>{ return data;})) :Object.entries(d.info).reduce((p:KeyValuePair<_MATCHING_O>,c)=>{
                    p[c[0]] = ConvertExecutableMap(c[1]);
                    return p;
                },{}), meta }
            }
            return { typeName: d.typeName,type:"array", subtype:d.subtype , info: getFunc(d.info, d.subtype) , meta }
        }
        case "object":
            return {type:"object",typeName: d.typeName,  info: typeof d.info==="string" ? (getFunc(d.info,"any") || ((data:any)=>{ return data;})) :  Object.entries(d.info).reduce((p:KeyValuePair<_MATCHING_O>,c)=>{
                p[c[0]] = ConvertExecutableMap(c[1]);
                return p; 
            },{}), meta };
        case "geoLine":
        case "geoMultiLine":
        case "geoPoint": 
        case "geoPoly":
        case "getMultiPt":
        default: return {type:d.type, typeName: d.typeName, info: getFunc(d.info, d.type), meta};
    }
    throw new Error("")
}
