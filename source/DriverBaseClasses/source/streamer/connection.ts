import { all_status, getLog } from "@rmf/sharedlibrary";
import { StreamerEvent } from "../index";
import { dataCallback, statusCallback } from "./definition";
import { StreamConfig, StreamDriverFactory, RESET_FAILED } from "./driver";

const local = getLog("local");

export abstract class Streamer < T extends StreamConfig> {

    //#region internal
    static instance : { [key: string] : Streamer<any> } = {}
    static DataCache = {time: new Date(),data:{}, status:{database:{}, app:{},storage:{},streamer:{},publisher:{},web:{}, notify:{}},system:{}}
    
    

    protected constructor( id: string, config: T, data: dataCallback, status: statusCallback,  driver: StreamDriverFactory <T> ){
        if(id!=="\t"){
            if(Streamer.instance[id]){
                throw "Streaming driver instance already existed";
            }
            Streamer.instance[id] = this;
        }
        this.config = config;
        this.id = id;
        this._data = data;
        this.__status=status;
        this.driver = driver;
        this._init();
    }
    abstract _init():void;

    reset():Promise<boolean>{
        return new Promise(res=>{
            this._init();
            this.connect().then((c)=>{
                c.subscribe().then((ok)=>{
                    if(!ok){
                        return this.close(RESET_FAILED).then(()=>res(false));    
                    }
                    res(true);
                }).catch(()=>{
                    this.close(RESET_FAILED).then(()=>res(false));
                })
            }).catch(()=>{
                this.close(RESET_FAILED).then(()=>res(false));
            })
        });
    }
    
    subscribe():Promise<boolean>{
        return new Promise((resolve,reject)=>{
            return this._subscribe().then(()=>{
                this.errorMessage=undefined;
                this.status( this.id, "running",new Date());
                resolve(true);
            }).catch(err=>{
                this.errorMessage=err || "Error message";
                this.status( this.id, "error",new Date());
                resolve(false);
            })
        })   
    }

    status (id: string, status : all_status, timestamp: Date ){
        if(status!=this.current_status){
            this.current_status = status;
            this.__status("streamer", id, status, timestamp);
        }
    }
    
    abstract _subscribe():Promise<boolean>;
    abstract connect():Promise<Streamer<T>>;
 
    protected data(id: string, topics:string,  data: serializable | JSONArray | JSONObject | Buffer, timeStamp: Date, isTable?:boolean):void{
        if(data===null)return;
        if(Buffer.isBuffer(data)){
            return this._data("@buffer",id,topics, "", data,timeStamp);
        }
        if(typeof data!=="object" || Array.isArray(data)){
            local.error("invalid object",data);
            return;
        }

        const d:{type?:string,id?:string,host?:string,timestamp?:number}=data as any;
        if(d.type && d.host && d.id){
            this._data(d.type,id,topics, d.host||"unknown host", d,d.timestamp?new Date(d.timestamp):new Date());
        }else{
            const _type=d.type||"unknown type";
            const _id = id||"-";
            const _host = d.host||"00000000"
            this._data(_type,_id,topics, _host, data||{},d.timestamp?new Date(d.timestamp):new Date());
        }

    }
    errorMessage: string | undefined;
    private _data: dataCallback 
    protected __status: statusCallback
    private __internal: boolean = false;
    private handler ?:NodeJS.Timeout;
    //#endregion
    abstract _close(err : string | undefined):Promise<void>;
    
    //virtual
    close(err : string | undefined, notry?:boolean):Promise<void>{
        this.errorMessage =err;
        this.status(this.id, "closing",new Date());
        if(this.handler)clearInterval(this.handler)
        return new Promise(resolve=>{
            if(err===undefined){
                StreamerEvent.emit("close",this.id);
            }
            this._close(err).finally(()=>{
                this.status(this.id,err?"error":"closed",new Date());
                if(err && err!==RESET_FAILED){
                    StreamerEvent.emit("error",this.id);
                }
                resolve();
            });
        })
    }
    get_status():all_status{
        return this.current_status;
    }
    private current_status : all_status = "unknown";
    readonly driver: StreamDriverFactory <T>
    readonly config: T
    readonly id: string
}
