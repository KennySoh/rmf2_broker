
import { ColumnOptions, ColumnString } from "@rmf/sharedlibrary";

import { StreamerInstance } from "./instance";
import { StreamConfig } from "@rmf/drivers/source/streamer/driver";
import { StreamDriverFactory } from "@rmf/drivers";
import { dataCallback, statusCallback, SubscribeConfig } from "@rmf/drivers/source/streamer/definition";

export interface StreamerConfig extends StreamConfig {
    userId:string|null,
    password:string|null,
    dataCallback:string|null
    vhost:string,
    protocol:string,
    queue:string[]|null
}

export class StreamerDriver extends StreamDriverFactory<StreamerConfig>  {
    constructor( data: dataCallback, status: statusCallback, register:boolean ){
        super( data, status,register,
            
            new ColumnString("protocol","string"),
            new ColumnString("userId","string"),
            new ColumnString("password","password"),
            new ColumnString("dataCallback","multiline"),
            new ColumnString("vhost","string"),
            new ColumnOptions("queue",[],false)

        );
    }
    protected _connect( id: string, config :StreamerConfig, data: dataCallback, status: statusCallback): Promise<StreamerInstance>{
        return new StreamerInstance( id, config, data, status,this).connect();
    }
    id(): string{
        return "plugin-rabbitmq"
    }
    prefix():string{
        return "amqp://"
    }
    readonly subscribe_type : SubscribeConfig = {mode:"table", field: [{label:"topic",type:"string"}]}
    readonly display:string = "RabbitMQ broker"
}

