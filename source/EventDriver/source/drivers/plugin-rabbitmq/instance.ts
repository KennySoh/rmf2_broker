
import { StreamerConfig, StreamerDriver } from "./streamer";
import {connect, Connection, Message} from "amqplib/callback_api"
import {v4} from "uuid"
import { getLog, replaceAll } from "@rmf/sharedlibrary";
import { Streamer } from "@rmf/drivers";
import { dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";

const logger = getLog();
const local = getLog("local")


export class StreamerInstance extends Streamer<StreamerConfig> {

    heartbeat?:NodeJS.Timeout;
    callback:(topic:string, buffer?:Buffer)=>(null |  Buffer|KeyValuePair<|element_type|null>)=(topic,buffer)=>{return buffer||null;}
    client?:Connection=undefined;

    constructor(id: string, config: StreamerConfig, data: dataCallback, status: statusCallback,  driver: StreamerDriver ){
        super(id, config, data,status, driver);
        this._init();
    }
    _init(){
        var config = this.config;
        if(config.dataCallback && config.dataCallback.length){
            const cb = config.dataCallback?.trim().toLowerCase()||"";
            if(cb==="buffer"){
                this.callback = (topic,buffer)=>{ 
                    if(!buffer)return null;
                    var uint32 = new Uint32Array(1);
                    uint32[0] = buffer.length;
                    var sz = Buffer.from(uint32);
                    return Buffer.concat([sz,buffer]);
                };
                return
            }else{
                this.callback =(topic,buffer)=>{
                    var txt = buffer?buffer.toString("utf-8"):null
                    if(txt){
                        try{
                            return JSON.parse(txt);
                        }catch(ex){
                            return {value:txt};
                        }
                    }
                    return null;
                }             
            }
        }else{
            this.callback = (topic,buffer)=>{ 
                try{
                    var txt = buffer?buffer.toString("utf-8"):null
                    return txt?JSON.parse(txt):null
                }catch(ex){
                    logger.error(ex);
                    return buffer;
                }
            }
        }
    }

    _subscribe():Promise<boolean>{
        return new Promise(res1=>{
            const _topics  = (this.config.topics||[""]);
            const topics = _topics.filter((x,i)=>_topics.indexOf(x)===i)
            if(topics.length===0)topics.push("");
            logger.debug("subscribing ............",this.id)
            const queue = topics.map(qu=>{
                const unique = qu.startsWith("#");
                if(unique){
                    qu = qu.substring(1);
                }else{
                    if(qu.startsWith("$"))qu=qu.substring(1);
                }

                return new Promise<boolean>(res=>{
                    if(this.client){
                        this.client.createChannel((err, channel)=>{
                            if(err){
                                logger.error("MQ channel create error",err);
                                return res(false);
                            }
                            channel.assertExchange(qu,"fanout", {durable:true},(err, exchange)=>{
                                if(err){
                                    logger.error("MQ exchange create error",err);
                                    return channel.close(()=>res(false));
                                }
                                const maq =`${qu}-${process.env.APP_NAME||process.env.NAME||"app"}`;

                                const qus = unique ? [ replaceAll(v4(),"-","") ] : [maq,...this.config.queue?.map(x=>`${qu}-${x}`)||[]];

                                Promise.all(qus.map(aq=>{
                                    return new Promise<boolean>(rr=>{
                                        logger.debug("creating queue",aq, "and listening to ",qu)
                                        channel.assertQueue(aq,{durable:true, autoDelete:true},(err, q)=>{
                                            if(err){
                                                logger.error("MQ create queue create error 123",qu,err);
                                                return channel.close(()=> rr(false));
                                            }
                                            channel.bindQueue(aq,qu,"",undefined,(err, ok)=>{
                                                
                                                if(err) {
                                                    logger.error("MQ bind queue create error");
                                                    return channel.close(()=> rr(false));
                                                }
                                                channel.consume(aq,(msg)=>{
                                                    if(msg===null)return;
                                                    
                                                    let ret = this.callback(qu, msg.content);
                                                    if(ret!==null &&  !Buffer.isBuffer(ret)){
                                                        ret=Object.entries(ret).reduce((p:KeyValuePair<element_type|null>,c)=>{
                                                            p[c[0]]=c[1];
                                                            return p;
                                                        },{})
                                                    }
                                                    const availHeader = ["pipeline","context", "service"];
                                                    availHeader.forEach(x=>{
                                                        if(msg.properties.headers?.[x]){    
                                                            ret = Object.assign({[`@${x}`]:msg.properties.headers[x]},ret);
                                                        }
                                                    })
                                                    
                                                    this.data(this.id,qu, ret||{},new Date(),false);
                                                    channel.ack(msg);
                                                })
                                                return rr(true);
                                            })
                                        });
                                    })
                                })).then(x=>{
                                    res(x.reduce((p,c)=>p||c,false));
                                })
                            });
                        });
                    }else{
                        logger.error("no queue")
                        res(false);
                    }
                })
            })
            Promise.all(queue).then((o)=>{
                res1(true);
            })
        });
    }
    connect():Promise<StreamerInstance>{
        return new Promise((res,rej)=>{
            connect({
                protocol:this.config.protocol?.length ? this.config.protocol:"amqp",
                hostname: this.config.url||"localhost",
                username: this.config.userId||undefined,
                password: this.config.password||undefined,
                vhost: this.config.vhost||"/",
                port:5672
            },(err, conn)=>{
                err && logger.error(err);
                if(err)return rej("connection error");
                logger.info("RabbitMQ Streaming system CONNECTED....")
                this.client=conn;
                res(this);
            });
        });
    }
    _close(err : string | undefined):Promise<void>{
        return new Promise(res=>{
            this.client ? this.client.close(()=>res()) : res();
        })
    }
}