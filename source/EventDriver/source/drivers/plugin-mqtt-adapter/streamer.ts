
import { ColumnString } from "@rmf/sharedlibrary";

import { StreamerInstance } from "./instance";
import {  StreamDriverFactory } from "@rmf/drivers";
import { dataCallback, statusCallback, SubscribeConfig } from "@rmf/drivers/source/streamer/definition";
import { StreamConfig } from "@rmf/drivers/source/streamer/driver";

export interface StreamerConfig extends StreamConfig {
    userId:string|null,
    password:string|null,
    dataCallback:string|null
}

export class StreamerDriver extends StreamDriverFactory<StreamerConfig>  {
    constructor( data: dataCallback, status: statusCallback, register:boolean ){
        super( data, status, register,
            new ColumnString("userId","string"),
            new ColumnString("password","password"),
            new ColumnString("dataCallback","multiline")
        );
    }
    protected _connect( id: string, config :StreamerConfig, data: dataCallback, status: statusCallback): Promise<StreamerInstance>{
        return new StreamerInstance( id, config, data, status,this).connect();
    }
    id(): string{
        return "plugin-mqtt-adapter"
    }
    prefix():string{
        return "mqtt://"
    }
    readonly subscribe_type : SubscribeConfig = {mode:"table", field: [{label:"topic",type:"string"}]}
    readonly display:string = " MQTT Client broker"
}

