//WORKER_THREAD


import "@rmf/databasedriver"
import {workerData, parentPort} from "worker_threads"
import { init } from "../root";
import { getLog, initiate } from "@rmf/sharedlibrary";

function isNumeric(n:string) {
    const x=parseFloat(n)
    return !isNaN(x) && isFinite(x);
};
const project = workerData.project as string[]|undefined;
const newColumn :{[key:string]:Function}=  (workerData.newColumn||[]).reduce((p:{[key:string]:Function},x:string)=>{
    const xx=x.indexOf("=");
    const _cmd = x.substring(xx+1);
    if(_cmd.startsWith("@")){
        try{
            p[x.substring(0,xx)]=new Function("data","return "+_cmd.substring(1));
        }catch(ex){

        }
    }else{
        const yy = _cmd.split("+").map(k=>{
            const b=k.trim();
            if(b.startsWith("[") && b.endsWith("]")) return "data[\""+b.substring(1,b.length-1)+"\"]";
            if(b.length>2 && b.startsWith('"') && b.endsWith('"')) return `"${b.substring(1,b.length-1)}"`;
            if(isNumeric(b))return b;
            return `"${b}"`;
        }).join(" + ");
        p[x.substring(0,xx)] = new Function("data", "return "+yy);
    }
    
    return p;
},{});


init(workerData.root);
initiate("DB_UTIL_WORKER",undefined,undefined,process.env.RMF_LOGGER_HOST).then(sh=>{
    const logger = getLog();
    const m:{[key:string]:string} = workerData.match||{};
    const emp = Object.keys(newColumn).length
    const data1 = ((workerData.data as any[])||[]).map<any>((data:any,i)=>{
        var t:DataSchema = data;
        if(project?.length){
            t = project.reduce((p:DataSchema,c)=>{
                if(data[m[c]]!==undefined) p[c]=data[m[c]];
                return p;
            },{})
        }else{
            const em =Object.entries(m);
            t = emp  ? {}: em.length ? em.reduce((p:DataSchema,c)=>{
                p[c[0]] = t[c[1]];
                return p;
            },{}) : t;
            
        }
        return Object.entries(newColumn).reduce((tq:any,x)=>{
            try{
                const yy =  x[1](t);
                tq[x[0]] = yy===undefined ? x[1](data) : yy;
            }catch(ex){
                logger.error(ex);
            }
            return tq
        },t)
    });

    parentPort?.postMessage(data1);
    sh();
});