import yaml from "js-yaml"
import fs from "fs"
import { OrionDataModel, YamlModel } from "../entities";
import { getLog, Broadcast, replaceAll, OPTION_DIEARE, fixType, ExtError } from "@rmf/sharedlibrary";
import { _MATCHING } from "@rmf/webappmodule/source/defiition";
import { ProcessYamlNode } from "@rmf/webappmodule";

const logger = getLog("local");


export function getDataModel(url:string,isNew:boolean,broadcast:Broadcast){
    const schema = replaceAll(url,"\\","/").split("/");
    const file = schema[schema.length-1];
    return new Promise<KeyValuePair<_MATCHING>>((res,rej)=>{
        const pro = schema[0].toLowerCase()===("https:") || schema[0].toLowerCase()===("http:") ? 
            new Promise<string>(res=>{
                fetch(url).then(d=>{
                    res(d.text());
                })
            }): new Promise<string>(res=>{
                if(url.endsWith(".yaml")){
                    fs.readFile(url,{encoding:"utf-8"},(err, data)=>{
                        data ? res(data): rej("no file found");
                    })
                }else{
                    (YamlModel.instance||new YamlModel(broadcast)).read({criteria:{key:"id",doc:{key:"$eq",doc:url}}}).then(x=>{
                        if(!x.data[0]?.fileData)return rej("no model found")
                            res(x.data[0].fileData)
                    })
                }
            })
        pro.then(d=>{
            const yam:any = yaml.load(d);
            logger.info(yam);
            const y = Object.entries(yam).reduce((p:[string,KeyValuePair<_MATCHING>][],k:any)=>{
                const y : KeyValuePair<OPTION_DIEARE> = k[1].properties;
                const u = Object.entries(y||{}).reduce((p:KeyValuePair<_MATCHING>,c)=>{
                    const t = c[1];
                    if(t){
                        t.typeName = c[1].type 
                    }
                    c[1].type=fixType(c[1].type);
                    p[c[0]] = ProcessYamlNode(c[1],c[0],isNew);
                    return p;
                },{}) 
                p.push([k[0],u])
                return p;
            },[]);
            if(y.length!==1)return rej(new ExtError(500,"invalid yaml "+url + " ("+y.length+")"));
            res(y[0][1]);
        })
    })
}
