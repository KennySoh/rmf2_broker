
import { MqttClient, connect } from "mqtt";
import { PublisherConfig } from "./publisher_driver";
import { PollingInstance, PublishDriverFactory, PublishInstance } from "@rmf/drivers";
import { DataCacheTemplate, statusCallback } from "@rmf/drivers/source/streamer/definition";

export class CustomPublisherInstance extends PollingInstance<PublisherConfig>{
    client?:MqttClient;
    formatter?:(data:DataCacheTemplate)=>string
    
    connect(isNew: boolean): Promise<PublishInstance<PublisherConfig>> {
        var self=this;
        this.client = connect(this.config.url, {
            username:this.config.userId,
            password: this.config.passwd,
            clean:true,
            clientId:this.id
        })
        try{
            if(this.config.formatter){
                this.formatter = new Function("data",this.config.formatter) as any
            }
        }catch(ex){

        }
        return new Promise((res,rej)=>{
            if(this.client){
                this.client.on('connect', function (err) {
                    res(self);
                })
            }else{
                rej();
            }
        });
    }
    _close(err?:string): Promise<void> {
        if(this.client){
            this.client.end();
        }
        return Promise.resolve();
    }
    //#region internal
    constructor(id: string, config : PublisherConfig,  status: statusCallback,driver: PublishDriverFactory<PublisherConfig>){
        super( id, config, status,driver);
    }
    _init(){}
    down_sample(arr: any[]){
        if(arr.length<=100)return arr;
        return arr.slice(0,100);
    }
    serializer(data:DataCacheTemplate){
        try{
            return this.formatter?this.formatter(data): JSON.stringify(data);
        }catch(ex){
            return JSON.stringify(data);
        }
    }
    //#endregion internal
    _write_data(data: DataCacheTemplate, topic:string|null):void{
        const msg = this.serializer(data);
        if(!this.client || Buffer.isBuffer(data))return;
        if(this.config.topics.length===0)return;
        const cl=this.client;
        const ind = topic===null ? this.config.topics :  this.config.topics.filter(x=>x===topic) ;
        if(ind.length===0)ind.push(this.config.topics[0]);
        ind.forEach(x=>{
            cl.publish(x,msg);
        })
    }
}