import {  OP, SYSTEM_CONSTANT, decrypt, getLog, isElement, replaceAll } from "@rmf/sharedlibrary"
import {config} from "dotenv"
import { ParameterModel } from "@rmf/sharedlibrary/source/column_type";
import { filterCondition } from "./database/utility"
import { getRoot } from "./root";
import path from "path";
import fs from "fs"
import {Worker} from "worker_threads"
import { TableDataDB } from "./database/data_table";

config({path:".env"});
export const SYSTEM_KEY = process.env.SYSTEM_KEY || ""

const logger=getLog("local")

export function getCodeClassName(s:string){
    return replaceAll(s,",","").split(" ").join("_");
}
export function QStr(s:string){
    return s.trim().indexOf(" ")>=0 ? `"${s}"` : s
}
export function GetActualType(c:ParameterModel){
    switch(c.type){
        case "number":
        case "integer":
        case "boolean":return c.type;
        case "date":return `Date`;
        case "dropdown":
        case "string": return "string"
        case "options": return `string[]`
        case "complex": return `any`
    }
}
export function GetColumnDef(c:ParameterModel):string{
    const cname = c.name;//.indexOf(" ")>=0?`"${c.name}"`:c.name;
    const isPK = c.isPK?"true":"false";
    switch(c.type){
        case "boolean": return `new ColumnBoolean("${cname}", ${isPK},undefined,"${c.alias}")`;
        case "complex":return `new ColumnComplex("${cname}", ${c.options.map(x=>GetColumnDef(x)).join("\n,")}, ${c.isPK} ,undefined,"${c.alias}" )`;
        case "date": return `new ColumnDate("${cname}", ${isPK},undefined,"${c.alias}")`;
        case "dropdown":return `new ColumnDropdown("${cname}",${JSON.stringify(c.options)},${isPK},undefined,"${c.alias}")`;
        case "number":return `new ColumnFloat("${cname}", ${isPK},undefined,"${c.alias}")`;
        case "integer":return `new ColumnInteger("${cname}",${isPK},undefined,"${c.alias}")`;
        case "options":return `new ColumnOptions("${cname}",${JSON.stringify(c.options)},${isPK}),undefined,"${c.alias}"`;
        case "string": return `new ColumnString("${cname}", ${c.SubType?`"${c.SubType}"`:"undefined"}, ${c.MaxLength!==undefined?c.MaxLength:"undefined"},${isPK},undefined,"${c.alias}")`;
    }
    return `new ColumnString("${c.name}", undefined,undefined,${isPK},undefined, "${c.alias}")`;
}

export function getData<T extends JSONObject>(entity: ParameterModel[], _data: Partial<T>, noMask?:boolean):T{
    return entity.reduce((p:JSONObject,c)=>{
        var d = _data[c.name];
        if(d!==null && d!==undefined){
            try{
                switch(c.type){
                    case "boolean":p[c.name]=typeof d==="boolean"?d:(d==="true" || d==="1" || d===1?true:false);break;
                    case "options":
                    case "complex":p[c.name]=typeof d==="string"?JSON.parse(d):(d instanceof Date || isElement(d)) ? null : d   ;break;
                    case "date":   p[c.name]=(typeof d==="string" || typeof d==="number" || d instanceof Date )?new Date(d):null;break;
                    case "integer":p[c.name] = typeof d==="string"?parseInt(d): (typeof d==="number"?Math.floor(d): 0);break;
                    case "number": p[c.name]= typeof d==="string"?parseFloat(d): (typeof d==="number"?d: 0);break;
                    case "string": if(!noMask && c.SubType==="password" && d.toString().startsWith("\t")){
                        p[c.name]=decrypt(new Buffer(d.toString().substring(1),"base64"),SYSTEM_CONSTANT.SYSTEM_SECRET);
                        break;
                    }
                    default: p[c.name]=d===null || d===undefined ? null : `${d}`;
                }
            }catch(e){
                logger.error(e);
                p[c.name]=null;
            }
        }
        return p;
    },{}) as T;
}

export function getCriteria(s:string):[string,CRITERIA]|null{
    const cOP=[...OP,"@@"] as const;
    const k = cOP.map(x=> s.indexOf(x)).filter(u=>u>=0).sort((a,b)=>a-b)[0];
    if(k===undefined)return null;
    const X = s.substring(k);

    return cOP.reduce((p:null|[string,CRITERIA],x)=>{
        if(p)return p;
        if(X.startsWith(x)){

            const field = s.substring(0,k);
            const op = x;
            const value = s.substring(k+x.length);
            if(op==="@@"){
                return [field, ["@@",value.split(",")]]
            }
            return [field,[op,value]];
        }
        return p;
    },null);
}

export function transformOp(op:OPERATOR|string):COMPARE_OPERATOR_KEY{
    switch(op){
        case "!=":return "$ne";
        case "<": return "$lt";
        case "<=":return "$lte";
        case "=":return "$eq";
        case ">":return "$gt";
        case ">=":return "$gte";
        case "~":return "$like";
    }
    throw new Error("invalid code")
}
export function getValueToType(d:data_type|"dropdown"|"options"|"complex"|"arrayModel"|"complexModel"|"file" , s:string):element_type{
    switch(d){
        case "arrayModel":
        case "complexModel":throw new Error("wrong type");
        case "boolean":return s==="Y" || s==="y" || s==="1";
        case "date":return new Date(s);
        case "integer":return parseInt(s);
        case "number":return parseFloat(s);
    }
    return s;
}
export function filterArray<T extends JSONObject>(data: T[], criteria:FilterCriteria|GroupFilterCriteria|null|undefined):T[]{
    if(!criteria)return data.slice(0)
    return data.filter(c=>filterCondition(c,criteria));
}

export function GetDataById<T extends {id:string}>(query:QueryCriteria, folder:string, entity: TableDataDB<T>,callback:(id:string,t:string)=>T, newColumn?:KeyValuePair<string> ){
    return new Promise<DataResult<T>>((res,rej)=>{
        try{
            if(query.criteria?.key==="id" && query.criteria.doc.key==="$eq" && `${query.criteria.doc.doc}`.startsWith("#")){
                const fn=`${query.criteria.doc.doc}`.substring(1);;
                fs.readFile(path.join("./config",folder,fn),{encoding:"utf-8"},(err, data)=>{
                    if(data){
                        try{
                            return res({data:[ callback(`#${fn}`,data) ],count:1});
                        }catch(ex){
                            logger.error(ex);
                            rej(ex);
                        }
                        
                    }else{
                        entity.read(query,newColumn).then(res).catch(rej);
                    }
                });
            }else{
                const fp=path.join("./config",folder);
                fs.readdir(fp,(err, dir)=>{
                    const y = (dir||[]);
                    (y.length?Promise.all(dir.map(fn=>new Promise<T|null>((r1,rj)=>{
                        fs.readFile(path.join(fp,fn),{encoding:"utf-8"},(err, data)=>{
                            if(data){
                                try{
                                    return r1(callback(`#${fn}`,data) );
                                }catch(ex){
                                    logger.error(ex);
                                    r1(null);
                                }
                            }
                        });
                    }))):Promise.resolve([null])).then(a=>{
                        entity.read({}, newColumn).then(k=>{
                            const y=k.data.concat(a.filter(x=>x) as T[]);
                            const worker = new Worker(getRoot(path.resolve(__dirname),"worker_threads/code_filter.js"), {
                                workerData: { data:y, criteria: query },
                                env:process.env
                            } as any);
                            worker.on("message",(data:DataResult<T>)=>{
                                worker.terminate().finally(()=>{
                                    res({
                                        data: data.data,count:data.count
                                    });
                                })
                            });
                            worker.on("error",(err)=>{
                                worker.terminate().finally(()=>{
                                    rej(err);
                                })
                            })
                        })
                    })
                })
                
            }
        }catch(ex){
            logger.error(ex);
            rej(ex);
        }
    }); 
}
