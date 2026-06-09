//WORKER_THREAD

import "@rmf/databasedriver";
import {workerData, parentPort, isMainThread} from "worker_threads"
import {getLog, initiate} from "@rmf/sharedlibrary"
import {init} from "../root"
import { DbDriver } from "@rmf/drivers";
import { _QueryData } from "./queryfn";
import { QueryFunctions } from "./queryfn";

import { DatabaseConfig } from "@rmf/drivers/source/database/utility";

function w(a:any){
    if(typeof a==="object")return JSON.stringify(a);
    if(typeof a==="symbol") return "<<symbol>>"
    if(typeof a==="function") return "<<function>>"
    return `${a}`
}

const  conn : KeyValuePair<{driver:string,conn: DatabaseConfig}>= workerData.conn
const queryStmt : QueryFunctions = workerData.query;
init(workerData.root);
initiate("query_process").then((shut)=>{
    const logger=getLog()
    
    const cc = Object.entries(conn);
    if(cc.length){
        Promise.all(cc.map(data=>{
            return new Promise<void>(res=>{
                const dri = DbDriver.drivers[data[1].driver];
                if(!dri) {
                    parentPort?.postMessage({error:"error"});
                    return shut();
                }
                dri.create(data[0],data[1].conn).then((tc)=>{
                    res();
                }).catch(()=>{
                    res();
                })
            });
        })).finally(()=>{
            logger.info("QUERYING DATA");
            _QueryData(queryStmt).then(data=>{
                parentPort?.postMessage(data);
                shut();
            }).catch((e)=>{
                parentPort?.postMessage({error:"unable to query", detail: e});
                shut();
            })
        })
    }else{
        parentPort?.postMessage({error:"unable to query", detail: "no coonnection"});
        shut();
    }
});