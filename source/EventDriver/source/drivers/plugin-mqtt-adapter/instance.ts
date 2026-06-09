
import log4js from "log4js"
import { StreamerConfig, StreamerDriver } from "./streamer";
import { IClientOptions, MqttClient, connect } from "mqtt";
import { Streamer } from "@rmf/drivers";
import { dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";
const logger = log4js.getLogger("plugin-mqtt");


export class StreamerInstance extends Streamer<StreamerConfig> {

    client? : MqttClient;
    heartbeat?:NodeJS.Timeout;
    callback:(topic:string, buffer?:Buffer)=>(null |  Buffer|KeyValuePair<|element_type|null>)=(topic,buffer)=>{return buffer||null;}

    constructor(id: string, config: StreamerConfig, data: dataCallback, status: statusCallback,  driver: StreamerDriver ){
        super(id, config, data,status, driver);
        this._init();
    }
    _init(){
        var config = this.config;
        if(config.dataCallback && config.dataCallback.length){
            const cb = config.dataCallback.trim().toLowerCase()||"";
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
                this.callback = new Function("topic","data",config.dataCallback) as any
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
        return new Promise(res=>{
            if(this.client){
                var t = ((this.config.topics||[]).length==0)?["TEST"]:this.config.topics;
                t=t.map(js=>{
                    try{
                        return JSON.parse(js).key?.topic||"TEST";
                    }catch(ex){
                        return js;
                    }
                })
                this.client.subscribe(t,(err=>{
                    this.status(this.id,"connected",new Date());
                    res(err?false:true);
                }))
            }else{
                res(false);
            }
        });
    }
    connect():Promise<StreamerInstance>{
        var a : IClientOptions= {reconnectPeriod:0};
        if(this.config.userId && this.config.password){
            a.username = this.config.userId;
            a.password = this.config.password;
        }
        
        return new Promise(res=>{
            this.client = connect(this.config.url, a);
            this.client?.on("message",(topic, payload)=>{
                var cb = this.callback(topic, payload);
                this.data(this.id,topic, cb||{},new Date());
            });
            var ret=false;
            this.client?.on("connect",()=>{
                ret=true;
                res(this);
            });
            this.client?.on("error",(err=>{
                this.client?.end();
                this.client=undefined;
                if(!ret)res(this);
                ret=false;
                this.close("ERROR");
            }))
        });
    }
    _close(err : string | undefined):Promise<void>{
        if(this.client){
            this.client.end();
        }
        return Promise.resolve();
    }
}