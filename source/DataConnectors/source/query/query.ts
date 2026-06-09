
import {Worker} from "worker_threads"
import path from "path"
import { QueryFunctions } from "./queryfn";
import { DbConnection } from "@rmf/drivers";
import {getRoot} from "../root"
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";


/**
 * 
 * @param param const  conn : KeyValuePair<{driver:string,conn: DatabaseConfig}>= workerData.connection
 * const queryStmt : QueryParameter = workerData.query;

 */

export function QueryData(param: QueryFunctions){
    return new Promise<JSONObject[]>((res,rej)=>{
        const conn = Object.entries(DbConnection.connections).reduce((p:KeyValuePair<{driver:string, conn: DatabaseConfig}>,c)=>{
            p[c[0]] = {
                driver: c[1].driver.name(), conn: c[1].Config
            }
            return p;
        },{})
        const worker = new Worker(getRoot(path.resolve(__dirname,".."),"query/process.js"), {
            workerData : { query: param , conn, root: getRoot(__dirname,null)},
            env:process.env
        });
        worker.on("message",(data:JSONObject[]&{error:any}&{msg:any})=>{
            worker.terminate().finally(()=>{
                Array.isArray(data)?res(data):rej(data);
            })
        });
        worker.on("error",(err)=>{
            worker.terminate().finally(()=>{
                rej({error:err.message});
            })
        })

    });
}///home/node/app/DatabaseDriver/target/query/process.js