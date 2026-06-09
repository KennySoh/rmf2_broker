import { PublishDriverFactory, StreamDriverFactory } from "@rmf/drivers";
import { PublishConfig } from "@rmf/drivers/source/publisher/driver";
import { AvailCacheTemplate, dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";
import { StreamConfig } from "@rmf/drivers/source/streamer/driver";
import { sequential } from "@rmf/sharedlibrary";

import * as MQTT from "./drivers/plugin-mqtt-adapter";
import * as AMQP from "./drivers/plugin-rabbitmq"

type EVENT_DRIVER = {
    filename:()=>string,
    name:()=>string,
    streamer:(dataCB: dataCallback, status: statusCallback, register:boolean)=> Promise<StreamDriverFactory<StreamConfig>>
    publisher:(schema:()=>AvailCacheTemplate, status:statusCallback, register:boolean)=> Promise<PublishDriverFactory<PublishConfig>>
}

const driverName =  [MQTT,AMQP].map<EVENT_DRIVER>(x=>{
    const e = x.filename().split("/").join("\\").split("\\").filter(x=>x.length);
    const fn = e[e.length-1];
     x.filename=()=>fn;  return x;
})

export function GetEvent(){ 
    return driverName;
};

export function initiate(data: dataCallback, status: statusCallback, cache:()=>AvailCacheTemplate){
    const k = driverName.map(k=>()=>{
        return new Promise<void>(res=>{
            k.streamer(data,status,true).finally(()=>{
                k.publisher(cache,status,true).finally(()=>{
                    res();
                })
            })
        })
    })
    return sequential(...k);
}