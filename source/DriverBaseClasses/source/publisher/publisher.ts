import { all_status, getLog, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { AvailCacheTemplate, DataCacheTemplate, statusCallback } from "../streamer/definition";
import { PublishConfig, PublishDriverFactory } from "./driver";

const logger = getLog();

export abstract class PublishInstance<T extends PublishConfig>{

    //#region internal
    subscribed: AvailCacheTemplate = {data:{},status:{}};
    readonly driver: PublishDriverFactory <T>
    protected cache : DataCacheTemplate  = {data:{}, status:{}};
    protected readonly id: string
    protected readonly config: T
    private current_status: all_status="unknown";
    private __status : statusCallback;
    
    get isEnable(){return this.config.active!==false;}
    constructor(id: string, config : T,  status: statusCallback, driver: PublishDriverFactory <T>){
        this.driver = driver;
        this.id = id;
        this.config = config;
        this.__status = status;
        

        PublishDriverFactory.instances[this.id] = this;
        this.driver = driver;
    }
    abstract _init():void;
    update_data(type: string, id: string, data:  Buffer|GENERIC_DATA_TYPE|all_status, timestamp: Date, topic:string[]|null ):boolean{
        if(!this.isEnable || Buffer.isBuffer(data))return false;
        if(!this.config.filter)return true;
        if(type==="status"){
            if(this.subscribed.status[id]){
                this.cache.status[id]=data as all_status;
                return true;
            }else{
                return false;
            }
        }else{
            if(this.subscribed.data[id]){
                this.cache.data[id] = Object.assign(this.cache.data[id]||{} , data );
                return true;
            }
            return false;
        }
    }
    process():void{
        if(Object.keys(this.cache.data).length==0 || Object.keys(this.cache.status).length===0)return;
        this.write_data(this.cache,null);
        this.cache = {data:{}, status:{}};
    }
    run(isNew:boolean):Promise<void>{
        this.status( this.id, "created",new Date());
        return new Promise((resolve,reject)=>{
            this._connect(isNew).then(client=>{
                this.status(this.id, "connected", new Date());
                this.handle = setInterval(()=>{
                    this.process();
                },this.config.polling||1000);
                resolve();
            }).catch((ex)=>{
                this.status(this.id, "error",new Date());
                reject(ex);
            })
        });
    }
    stop(errReason: string | undefined):Promise<void>{
        if(this.handle){
            clearInterval(this.handle);
        }
        return new Promise(resolve=>{
            this.close().then(()=>{
                resolve();
                this.status( this.id, errReason?"error":"closed",new Date());
            }).catch(ex=>{
                logger.error(ex);
                resolve();
            })
        });
    }
    status( id: string, status : all_status, timestamp: Date ){
        if(this.current_status!=status){
            this.current_status = status;
            this.__status("publisher",id,status, timestamp);
        }
    }
    get_status(){
        return this.current_status;
    }

    //#endregion internal
    _connect(isNew:boolean){
        return new Promise((res,rej)=>{
            this.connect(isNew).then(()=>{
                this.status(this.id,"connected",new Date());
                res(this);
            }).catch(()=>{
                this.status(this.id,"error",new Date());
                rej();
            })
        })
    }
    abstract connect(isNew:boolean):Promise<PublishInstance<T>>
    abstract _close(err?:string):Promise<void>
    private __internal:boolean=false;
    close(err?:string):Promise<void>{
        return new Promise<void>(res=>{
            if(this.handle)clearInterval(this.handle);
            this._close(err).then(()=>{
                if(err){
                    if(this.__internal==false){
                        this.__internal=true;
                        setTimeout(() => {
                            this.run(true).then(()=>{
                                this.__internal = false;
                            }).catch(()=>{
                                this.__internal = false;
                                this.close("error");
                            })
                        }, 18000);
                    }
                }
                res();
            })
        });
    }
    private handle : NodeJS.Timeout | undefined
    protected abstract write_data(data:DataCacheTemplate, topic:string|null):void
    
}
export abstract class PollingInstance<T extends PublishConfig> extends PublishInstance<T>{
    //#region internal
    constructor( id: string, config : T,  status: statusCallback,driver: PublishDriverFactory <T>){
        super(id, config, status,driver);
    }
    write_data(data: DataCacheTemplate, topic:string):void{
        try{
            this._write_data(data, topic);
        }catch(ex){
            this.close("Error write on publish polling").finally(()=>{});
        }
    }
    //#endregion internal
    abstract _write_data(data:DataCacheTemplate, topic:string):void;
}
export abstract class EventInstance < T extends PublishConfig> extends PublishInstance<T>{
    //#region internal
    constructor(id: string, config : T,  status: statusCallback,driver: PublishDriverFactory <T>){
        super( id, config, status,driver);
    }
    write_data(data:DataCacheTemplate, topic:string|null):void{ }
    update_data(type: "data" | "status", id: string, data:  Buffer|GENERIC_DATA_TYPE|all_status, timestamp: Date, topic:string[]|null ):boolean{
        var check = super.update_data(type, id, data, timestamp, topic);
        if(check){
            try{
                this.publish(type, id, SYSTEM_CONSTANT.HOST, data, timestamp, topic);
            }catch(ex){
                this.close("error publishing event").finally(()=>{});
                return false;
            }
            return true;
        }
        return false;
    }
    //#endregion
    abstract publish(type: string, id: string, host:string, data: JSONArray|JSONObject|serializable|Buffer|null, timestamp : Date, topic:string[]|null ):void
}
