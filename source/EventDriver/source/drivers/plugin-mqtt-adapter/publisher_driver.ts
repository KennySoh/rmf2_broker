
/*import { Columns, Publisher } from "@orca/server-interfaces"
import { WebAppConfig } from "@orca/server-interfaces/source/definition"
import { Version, all_avail_schema, statusCallback } from "@orca/shared_utility/declare/library/definition"*/
import { ColumnInteger, ColumnString } from "@rmf/sharedlibrary"
import { CustomPublisherInstance } from "./polling_instances"
import { PublishConfig } from "@rmf/drivers/source/publisher/driver";
import { PublishDriverFactory } from "@rmf/drivers"
import { AvailCacheTemplate, statusCallback } from "@rmf/drivers/source/streamer/definition";
/**use the following import for Event base triggering */
//import {CustomPublisherInstance} from "./event_instances"

export interface PublisherConfig  extends PublishConfig {
    userId:string,
    passwd:string,
    formatter:string,
    polling:number
}


const config_columns = [
    new ColumnString("userId", "string"),
    new ColumnString("passwd","password"),
    new ColumnString("formatter","multiline"),
    new ColumnInteger("polling")
];

export class PublishDriver extends PublishDriverFactory<PublisherConfig>{
    constructor( schema:()=>AvailCacheTemplate, status: statusCallback, register:boolean){
        super( status,schema,register, ...config_columns)
    }
    //#endregion internal
    id(): string{
        return "plugin-mqtt-adapter"
    }
    prefix():string{
        return "mqtt://"
    }
    readonly display:string = "MQTT publisher"
    
    
    protected  _create(id: string, config : PublisherConfig, status: statusCallback, driver: PublishDriver ){//Publisher.PublishInstance<PublisherConfig>{
        return new CustomPublisherInstance(id,config,status,this);
    }
}