import { getLog } from "@rmf/sharedlibrary"
import fs from "fs"
import path from "path"
export type HOST_TYPE={url:string,description?:string,base?:string}
export type JS_TYPE = {source:string,internal?:HOST_TYPE, external?:HOST_TYPE, alias?:string,test?:HOST_TYPE}
export type INFO = {version:string,title:string,description:string}

const logger=getLog();

export function updateSwagger(...hostname:({url:string, description?:string}|any)[]){
    return hostname.filter(x=>x.url?.length);
}

export function replaceWithEnvVars(text:string) {
    return text.replace(/\$\{(\w+)\}/g, (match, variable) => {
      return process.env[variable] || match;
    });
}

export function fix(k:any){
    if(typeof k==="object"){
        return Object.entries(k).reduce((p:any,c)=>{
            p[c[0]]=fix(c[1]);
            return p;
        },{})
    }
    if(typeof k==="string"){
        return replaceWithEnvVars(k);
    }
}

export function getData(uri:string):Promise<null|{info:INFO,servers?:any[]}>{
    const u=uri.trim().toUpperCase();
    return new Promise(res=>{
        if(u.startsWith("HTTP://") || u.startsWith("HTTPS://")){
            return fetch(uri).then(o=>{
                o.json().then(x=>res(x)).catch(()=>res(null));
            }).catch(()=>{
                res(null);
            })
        }
        fs.readFile(uri,{encoding:"utf-8"},(err, data)=>{
            if(!data)return fs.readFile(path.join(__dirname,"..",uri),{encoding:"utf-8"},(err, data)=>{
                if(data===null)res(null);
                try{
                    res(JSON.parse(data));    
                }catch(ex){
                    err && logger.error("error data",data);
                }
            })
            res(JSON.parse(data));
        })
    });
}
