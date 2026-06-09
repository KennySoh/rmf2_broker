//WORKER_THREAD

import { isGroupFilter, find, get_filter, initiate, isElement } from "@rmf/sharedlibrary"
import {workerData, parentPort} from "worker_threads"
import fs from "fs"
import { DatabaseServer, ServerConfig } from "./DatabaseServer";
import { AUTH_TYPE, getHeader } from "./utility";
import {shutdown} from "log4js"
import { init } from "../../../root"

init(workerData.root);

export type  COLUMN_CONFIG = { name: string; type: "string" | "number" | "boolean" | "integer" | "date" |"object"|"array"; len?: number | undefined; }

initiate("REST_API_WORKER",undefined,undefined,process.env.RMF_LOGGER_HOST).finally(()=>{
    const {Config, criteria,Column,  Auth } = workerData as {Config: ServerConfig,mode?:"schema", Auth?: AUTH_TYPE, criteria?: QueryCriteria, Column?:COLUMN_CONFIG[]}

    function getArray(d:JSONArray):JSONObject[]{
        return d.map(x=>x===null || isElement(x)?{value:x}:Array.isArray(x)?{value:x}:x);
    }


    let dataCallback: (data:JSONArray|JSONObject)=>JSONObject[] = (data:JSONObject|JSONArray)=>Array.isArray(data)?getArray(data):[data];



    function get(value:element_type | null | JSONObject | JSONArray){
        return value===null || isElement(value) ? {value} : value;
    }

    function GetURL(url:string, data:JSONObject|JSONArray){
        const m = url.indexOf("/",1);
        if(m<0)return data;
        const key = url.substring(1,m);
        if(Array.isArray(data)){
            const val=parseInt(key);
            return get(data[val]);
        }
        if(data[key]===undefined)return {};
        return GetURL(url.substring(m),get(data[key]));
    }
    if(Config.callback?.startsWith("/")){
        dataCallback = (data:JSONArray|JSONObject)=>{
            const y = GetURL(Config.callback||"",data);
            return Array.isArray(y)?getArray(y):[y];
        }
    }

    getHeader(Config,Auth).then(token=>{
        const header:HeadersInit = [];
        if(!Config.auth.authUrl){
            if(Config.auth.userId.length && Config.auth.password.length){
                header.push(["Authorization","Basic "+Buffer.from(Config.auth.userId+":"+Config.auth.password).toString("base64")]);
            }
        }else{
            header.push(["Authorization","Bearer "+token.key]);
        }
        fetch(Config.host,{
            method:Config.method||"get",
            headers: header.concat(...Object.entries(Config.headers||{})),
            body: Config.body
        }).then(data=>{
            data.json().then(d=>{
                const i = dataCallback(d);
                let resp = Array.isArray(i)?i:[i];
                if(criteria?.criteria){
                    const cr=criteria.criteria;
                    resp = resp.filter(x=>Array.isArray(x)?false: get_filter(cr,x===null || isElement(x)?{value:x}:x));
                }

                if(Column){
                    resp = resp.map(x=>{
                        return Column.reduce((p:JSONObject,c)=>{
                            switch(c.type){
                                case "boolean":p[c.name] = !!x[c.name];break;
                                case "integer":{
                                    const y = x[c.name];
                                    p[c.name] = y===null || y===undefined ? y : ( typeof y==="number" ? y : parseInt(`${y}`));
                                    break;
                                }
                                case "number":{
                                    const y = x[c.name];
                                    p[c.name] = y===null || y===undefined ? y : ( typeof y==="number" ? y : parseFloat(`${y}`));
                                    break;
                                }
                                case "string":{
                                    const y = x[c.name];
                                    p[c.name] = y===null || y===undefined ? y : ( typeof y==="number" ? y : (`${y}`));
                                }break;
                                case "array":{
                                    const y = x[c.name];
                                    p[c.name]=Array.isArray(y) ? y: null;
                                }break;
                                case "object":{
                                    p[c.name]=x[c.name];
                                }
                            }
                            return p;
                        },{});
                    })
                }

                if(criteria?.order?.field){
                    const cr=criteria.order
                    const asc = cr.ascending ? 1:-1
                    const f = cr.field;
                    resp = resp.sort((a,b)=>{
                        if(a===null || b===null || isElement(a) || isElement(b) || Array.isArray(a) || Array.isArray(b))return 0;
                        const x = a[f], y=b[f];
                        if((x===null || x===undefined) && (y===null || y===undefined) )return 0;
                        if(x===null || x===undefined)return 1;
                        if(y===null || y===undefined)return -1;
                        if(isElement(x) && isElement(y)){
                            return x > y ? asc: -asc
                        }
                        return 0;
                    });
                }
                const count = resp.length
                if(criteria?.pagination){
                    const cr=criteria.pagination
                    const sz = cr.page_size;
                    const offset = sz * cr.current_page;
                    const last = offset + sz;
                    resp=resp.slice(offset,last);
                }
                const column = Object.entries(d[0]||{}).map<COLUMN_CONFIG>(c=>{
                    let tt = typeof c[1];
                    switch(tt){
                        case "bigint":
                        case "number": return {name: c[0], type:"number"};
                        case "boolean":return {name: c[0], type: "boolean"};
                        case "function":
                        case "object":return {name: c[0], type:  Array.isArray(c[1])?"array":"object"};
                        case "string":
                        case "symbol":return {name: c[0], type:"string"};
                        case "undefined":return {name:c[0],type:"string"};
                    }
                })
                parentPort?.postMessage({data: resp, count, column , error:undefined});
                shutdown(()=>{})
            }).catch(ex=>{
                parentPort?.postMessage({error:ex.toString()})
                shutdown(()=>{})
            });
        }).catch(ex=>{
            parentPort?.postMessage({error:ex.toString()})
            shutdown(()=>{})
        })
    })


});