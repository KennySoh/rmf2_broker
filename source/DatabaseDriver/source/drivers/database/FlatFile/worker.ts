//WORKER_THREAD

import { isGroupFilter, find, get_filter, initiate } from "@rmf/sharedlibrary";
import {workerData, parentPort} from "worker_threads"
import fs from "fs"
import { init } from "../../../root"

init(workerData.root);
const {header, delimiter} = workerData.config;
const  col : {name:string, type:"integer"|"number"|"date"|"string"}[] = workerData.col;

initiate("FLAT_FILE_WORKER",undefined,undefined,process.env.RMF_LOGGER_HOST).then((lg)=>{
    fs.readFile("./data/"+workerData.name+"_config_file",{encoding:"utf-8"},(Err, data)=>{
        const d = (data||"").split("\n").map(e=>e.trim()).slice(header?1:0).filter(x=>x.length)
        let o = d.reduce((p:KeyValuePair<element_type|null>[],c)=>{
            const row = c.split(delimiter);
            const cur = col.reduce((x:KeyValuePair<element_type|null>,y,i)=>{
                if(row[i]==="null"){
                    x[y.name]=null;
                }else{
                    switch(y.type){
                        case "date": x[y.name] = new Date(row[i]);break;
                        case "integer":x[y.name] = parseInt(row[i]);break;
                        case "number": x[y.name] = parseFloat(row[i]);break;
                        default: x[y.name] = row[i];
                    }
                }
                return x;
            },{})
            if(workerData.stmt[1].criteria){
                const t = (get_filter(workerData.stmt[1].criteria as any,cur));
                if(t){
                    p.push(cur);
                }
            }else{
                p.push(cur);
            }

            return p;
        },[]);
        const cr : QueryCriteria = workerData.stmt[1];
        if(cr.order?.field){
            const asc = cr.order.ascending ? 1:-1
            const f = cr.order.field;
            o = o.sort((a,b)=>{
                const x = a[f], y=b[f];
                if(x===null)return 1;
                if(y===null)return -1;
                return x > y ? asc: -asc
            });
        }
        const cnt = o.length
        if(cr.pagination){
            const sz = cr.pagination.page_size;
            const offset = sz * cr.pagination.current_page;
            const last = offset + sz;
            o = o.slice(offset,last);
        }
        parentPort?.postMessage({data:o, count:cnt, column:col});
        lg();
    })

});