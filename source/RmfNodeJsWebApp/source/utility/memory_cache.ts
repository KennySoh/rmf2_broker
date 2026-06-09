import { RedisClientType, createClient } from "redis";
import "@rmf/sharedlibrary"
import et from "events";
import { getLog } from "@rmf/sharedlibrary";
import { dataCallback } from "@rmf/drivers/source/streamer/definition";

export const StreamingEvent=new et.EventEmitter();

const logger=getLog();
export class MemoryCache {
    static instance:MemoryCache;
    client: RedisClientType<any>;
    timeOut?:number
    readonly config:{url:string, username?:string,password?:string,database:number}
    constructor(host:string|undefined, db:number=15, timeOut?:number,user?:string,pwd?:string){
        this.timeOut = timeOut;
        if(MemoryCache.instance)throw "Memory Cache already created";
        MemoryCache.instance=this;
        this.config={
            url: host||(process.env.HOST_REDIS?`redis://${process.env.HOST_REDIS}:${process.env.PORT_REDIS||"6379"}`:undefined)||"redis://127.0.0.1:6379",
            username:user||process.env.REDIS_USERNAME,
            password:pwd||process.env.REDIS_PASSWORD,
            database: (db<0 || db>15)?15:db
        }
        this.client = createClient(this.config);
        this.client.on("error",(err:any)=>{
            logger.error("Redis disconnected",err);
            process.exit(1);
        });
        
    }
    flush(){
        return new Promise<void>(res=>{
            this.client.flushDb().finally(()=>{
                res();
            })
        })
    }
    connect():Promise<this> {
        return new Promise((res,rej)=>{
            this.client.connect().then(()=>{

                res(this);
            }).catch((ex:any)=>{
                logger.error(ex);
                rej(ex);
            });
        })
    }
    getKey(service:string|null, path:string|null){
        return `data-cache-${service||""}-${path||""}`
    }
    getCache(service:string|null, path:string|null ): Promise<KeyValuePair<null|KeyValuePair<null|KeyValuePair<serializable|null>>>>{
        return new Promise((res,rej)=>{
            this.client.get(this.getKey(service,path)).then((d:any)=>{
                res(JSON.parse(d||"{}"));
            }).catch(rej);
        })
    }
    
    setCache(service:string|null, path:string|null, data:KeyValuePair<null|KeyValuePair<null|KeyValuePair<serializable|null>>>, timeOut?:number ) {
        return new Promise<void>((res,rej)=>{
            this.client.set(this.getKey(service,path),JSON.stringify(data),{EX:timeOut||this.timeOut}).then(()=>res()).catch(rej);
        });
    }
    receiveEvent:dataCallback|undefined=undefined;


    close(){
        return this.client.shutdown("SAVE")
    }
}


