
import { ColumnInteger, ColumnOptions, ColumnString } from "@rmf/sharedlibrary"
import { CustomPublisherInstance } from "./event_instances"
import { PublishConfig } from "@rmf/drivers/source/publisher/driver";
import { PublishDriverFactory } from "@rmf/drivers"
import { AvailCacheTemplate, statusCallback } from "@rmf/drivers/source/streamer/definition";
export interface PublisherConfig  extends PublishConfig {
    formatter:string,

    userId:string,
    password:string,
    vhost:string,
    protocol:string
}


const config_columns = [
    new ColumnString("userId", "string"),
    new ColumnString("password","password"),
    new ColumnString("formatter","multiline"),
    
    new ColumnString("vhost","string"),
    new ColumnString("protocol","string")
];

export class PublishDriver extends PublishDriverFactory<PublisherConfig>{
    constructor( schema:()=>AvailCacheTemplate, status: statusCallback, register:boolean){
        super( status,schema,register, ...config_columns)
    }
    //#endregion internal
    id(): string{
        return "plugin-rabbitmq"
    }
    prefix():string{
        return "amqp://"
    }
    readonly display:string = "mq_publisher"
    
    
    protected  _create(id: string, config : PublisherConfig, status: statusCallback, driver: PublishDriver ){//Publisher.PublishInstance<PublisherConfig>{
        return new CustomPublisherInstance(id,config,status,this);
    }
}