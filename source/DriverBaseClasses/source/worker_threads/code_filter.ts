//WORKER_THREAD

import "@rmf/databasedriver"
import { get_filter } from "@rmf/sharedlibrary";
import {workerData, parentPort} from "worker_threads"
import { init } from "../root"

let data: KeyValuePair<any>[] = workerData.data;
const cr:QueryCriteria = workerData.criteria;


init(workerData.root);

if(cr.criteria){
    const c=cr.criteria;
    data = data.filter(d=>get_filter(c,d));
}
if(cr.order?.field){
    const asc = cr.order.ascending ? 1:-1
    const f = cr.order.field;
    data = data.sort((a,b)=>{
        const x = a[f], y=b[f];
        if(x===null)return 1;
        if(y===null)return -1;
        return x > y ? asc: -asc
    });
}
const count = data.length
if(cr.pagination){
    const sz = cr.pagination.page_size;
    const offset = sz * cr.pagination.current_page;
    const last = offset + sz;
    data = data.slice(offset,last);
}
const s:DataResult<any> = {
    data, count
}
parentPort?.postMessage({data, count});