import { MqttClient, connect } from "mqtt";
import { PublisherConfig } from "./publisher_driver";
import log4js from "log4js"
import { EventInstance, PublishInstance, PublishDriverFactory } from "@rmf/drivers";
import { statusCallback } from "@rmf/drivers/source/streamer/definition";
import {PublishConfig} from "@rmf/drivers/source/publisher/driver"
import { isElement } from "@rmf/sharedlibrary";

const logger = log4js.getLogger("mqtt")

export class CustomPublisherInstance extends EventInstance<PublisherConfig>{
    client?:MqttClient;
    _init(): void {
    }
    _close(err?: string): Promise<void> {
        if(this.client){
            this.client.end();
        }
        return Promise.resolve();
    }
    connect(isNew: boolean): Promise<PublishInstance<PublisherConfig>> {
        var self=this;
        this.client = connect(this.config.url, {
            username:this.config.userId,
            password: this.config.passwd,
            clean:true,
            clientId:this.id
        })
        return new Promise((res,rej)=>{
            if(this.client){
                this.client.on('connect', function (err) {
                    res(self);
                })
                this.client.on("error",function(err){
                    logger.error(err);
                    rej();
                })
            }else{
                rej();
            }
        });
    }
    //#region internal
    constructor(id: string, config : PublisherConfig,  status: statusCallback,driver: PublishDriverFactory<PublisherConfig>){
        super( id, config, status,driver);
    }
    
    //#endregion
    publish(type:string, id: string, host:string, data : JSONArray|JSONObject|serializable|Buffer, timestamp : Date, topic:string[]|null ):void{
        if(!this.client || Buffer.isBuffer(data))return;
        if(this.config.topics.length===0 || (topic && topic.length===0) )return;
        const cl=this.client;
        const dict = (topic||[]).reduce((p:KeyValuePair<boolean>,c)=>{p[c[0]]=true;return p;},{})
        const ind = topic===null ? this.config.topics :  this.config.topics.filter(x=>dict[x]) ;;
        if(ind.length===0)ind.push(this.config.topics[0]);
        ind.forEach(x=>{
            cl.publish(x,JSON.stringify(Object.assign({type,id,host},isElement(data) || Array.isArray(data)?{value:data}:data)));
        })
        
    }
}
