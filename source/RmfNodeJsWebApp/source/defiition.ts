import { replaceAll, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { randomUUID } from "crypto";

export class FuncParam {
    static inst = new FuncParam();
    CACHE : KeyValuePair<number> = {};
    get UUID() { return "urn:"+replaceAll(randomUUID(),"-",":");}
    get TIME() { return new Date();}
    get APP_NAME() { return SYSTEM_CONSTANT.APP_NAME;}
    Counter(label:string, size:number=5){
        const ret = (this.CACHE[label]||0)+1;
        this.CACHE[label] = ret;
        return `${ret}`.padStart(size,"0");
    }
}



export type FUNC = (data:any,sys:FuncParam)=>string|number|Date|boolean|null;

export type _MATCHING ={type:"boolean"|"integer"|"number"|"string"|"date"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine",info: string|null, typeName?:string, meta?:KeyValuePair<string> , remark?:string }
| {type:"array", subtype:"boolean"|"integer"|"number"|"string"|"date"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine", info: string|null, typeName?:string, meta?:KeyValuePair<string> , remark?:string}
| {type:"array", subtype:"object", info: KeyValuePair<_MATCHING>|string, typeName:undefined, meta?:KeyValuePair<string> , remark?:string}
| {type:"object", info: KeyValuePair<_MATCHING>|string, typeName?:string, meta?:KeyValuePair<string> , remark?:string}

export type _MATCHING_O ={type:"boolean"|"integer"|"number"|"string"|"date"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine",info: null|FUNC , typeName:undefined|string, meta:KeyValuePair<FUNC>}
| {type:"array", subtype:"boolean"|"integer"|"number"|"string"|"date"|"geoPoint"|"geoPoly"|"geoLine"|"getMultiPt"|"geoMultiLine", info: FUNC|null, typeName:undefined|string, meta:KeyValuePair<FUNC>}
| {type:"array", subtype:"object", info: KeyValuePair<_MATCHING_O>|FUNC, typeName:undefined, meta:KeyValuePair<FUNC>}
| {type:"object", info: KeyValuePair<_MATCHING_O>|FUNC ,typeName?:string, meta:KeyValuePair<FUNC>}

