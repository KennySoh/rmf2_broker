import { getLog } from "@rmf/sharedlibrary"
import Event from "events";
import { Streamer } from "./streamer/connection"

export * from "./database/data_connection"
export {DbDriver} from "./database/data_driver"
export {TableDataDB,SystemDataTable, CustomTable} from "./database/data_table"
export * from "./utility"
export {tableCurdRoute} from "./database/webController"
export {parseStatement,ParamSequence,NumberSequence,DbTransact} from "./database/utility"

export {StreamDriverFactory} from "./streamer/driver"
export {PublishDriverFactory} from "./publisher/driver"
export {Streamer} from "./streamer/connection"
export {PollingInstance, EventInstance,PublishInstance} from "./publisher/publisher"

const Handler:KeyValuePair<NodeJS.Timeout>={};

const logger = getLog();

export const StreamerEvent = new Event.EventEmitter();

StreamerEvent.addListener("error",(id)=>{
    if(Handler[id])return;
    Handler[id]=setInterval(()=>{
        Streamer.instance[id] && Streamer.instance[id].reset().then((ok)=>{
            if(ok && Handler[id]){
                clearInterval(Handler[id] as NodeJS.Timeout);
                delete Handler[id];
            }
        }).catch(ex=>{
            logger.error(ex,"retrying in 10s")
        })
    },10000);
});
StreamerEvent.addListener("close",(id)=>{
    Handler[id] && clearInterval(Handler[id]);
    delete Handler[id];
})