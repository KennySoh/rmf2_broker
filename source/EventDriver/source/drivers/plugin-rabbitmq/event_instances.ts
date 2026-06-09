import { PublisherConfig } from "./publisher_driver";
import { Connection, connect, Channel } from "amqplib/callback_api";

import { getLog, sequential } from "@rmf/sharedlibrary";
import { EventInstance, PublishDriverFactory, PublishInstance } from "@rmf/drivers";
import { statusCallback } from "@rmf/drivers/source/streamer/definition";
const logger = getLog();
const local=getLog("local")

export class CustomPublisherInstance extends EventInstance<PublisherConfig>{
    client?:Connection;
    channel?:Channel
    _init(): void {
    }
    _close(err?: string): Promise<void> {
        return new Promise<void>(res=>{
            if(this.client)return this.client.close(res);
            res();
        })
    }
    connect(isNew: boolean): Promise<PublishInstance<PublisherConfig>> {
        return new Promise((res,rej)=>{
            connect({
                protocol:this.config.protocol?.length ? this.config.protocol:"amqp",
                hostname: this.config.url,
                username: this.config.userId||undefined,
                password: this.config.password||undefined,
                vhost: this.config.vhost||"/",
                port:5672
            },(err, conn)=>{
                if(err){
                    logger.error("MQ Pub connection error",err)
                    return rej("connection error");
                }
                this.client=conn;
                conn.createChannel((err, channel)=>{
                    if(err){
                        logger.error("MQ Pub Channel connection error",err)
                        return conn.close((rej));
                    }
                    this.config.topics.reduce((p:Promise<Channel>,c)=>{
                        return new Promise<Channel>(res=>{
                            p.then(cs=>{
                                cs.assertExchange(c,"fanout",{durable:true},(err,mom)=>{
                                    if(err){
                                        logger.error("MQ Pub Exchange connection error")
                                        return res(cs);
                                    }
                                    err && logger.error("PUB_EXCHANGE ERRIR, ",err)
                                    
                                    res(cs);
                                })
                            });
                        })
                    },Promise.resolve(channel)).then(cc=>{
                        this.channel=cc;
                        res(this);
                    })
                    
                })
            });
        });
    }
    //#region internal
    constructor(id: string, config : PublisherConfig,  status: statusCallback,driver: PublishDriverFactory<PublisherConfig>){
        super( id, config, status,driver);
    }
   
    //#endregion

    publish(type: string, id: string, host:string, data :JSONArray|JSONObject|serializable|Buffer, timestamp : Date, topic:string[]|null ):void{
        if(this.config.topics.length===0 || Buffer.isBuffer(data) || !this.channel)return;
        if(!topic || topic.length===0)return;
        const def = topic[0];
        const dict = topic.reduce((p:KeyValuePair<boolean>,c)=>{p[c[0]]=true;return p;},{});
        const ch=this.channel , top = topic===null? this.config.topics : (this.config.topics.filter(x=>dict[x]) );
        if(top.length===0)top.push(def);
        top.forEach(t=>{
            ch.publish(t,"",Buffer.from(JSON.stringify({type,id,host, data,timestamp:timestamp.getTime()})));
        });
    }
}
