import { ColumnBase, ColumnOptions, ColumnString, ColumnDefinition, decrypt, all_status, ComplexModel, getLog, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { dataCallback, statusCallback, subscribeOutput } from "./definition";
import { Streamer } from "./connection";

const logger=getLog();
const local=getLog("local")

export const RESET_FAILED = "%RESET_FAILED%"

export interface StreamConfig extends JSONObject {
    url : string
    topics: string[]
}


export abstract class StreamDriverFactory <T extends StreamConfig>  {

    //#region internal 
    static driver : { [key: string] : StreamDriverFactory<any> } = {}
    readonly parent : ColumnDefinition[] = [
        
    ]
    browse(id:string,config:T,node:string|undefined):null|"integer"|"number"|"range"|Promise<subscribeOutput>{
        return null
    }
    protected constructor(data: dataCallback, status: statusCallback, register:boolean, ...columns: ColumnDefinition[] ){
        if(register){
            if(this.id() in StreamDriverFactory.driver){
                logger.fatal(`${this.id()} is already created`);
                throw "instance already exist"
            }    
            StreamDriverFactory.driver[this.id()] = this;
        }
        var url: ColumnDefinition|null=null, topics: ColumnDefinition|null=null;
        var temp = columns.reduce((p: ColumnDefinition[],c)=>{
            if(c.name=="url"){ url = c; return p; }
            if(c.name=="topics"){ topics = c as ColumnOptions; return p; }
            
            p.push(c);
            return p;
        },[])
        if(!url){
            url = new ColumnString("url","string",undefined,undefined,{required:true});
        }
        if(!topics){
            topics = new ColumnOptions("topics",[],undefined,{description:null,meta:null})
        }

        this.parent = [   url, topics, ...temp    ]
        this.data_update = data;
        this.status_update = status;
    }
    
    connect(id: string, config: T):Promise<Streamer<T>>{
        const m = this.parent.filter(x=>x.type==="string" && x.SubType==="password");
        const y:any=Object.assign({},config);
        m.forEach(c=>{
            
            
            if(`${y[c.name]}`.startsWith("\t")){
                try{
                    y[c.name] = decrypt(Buffer.from(`${y[c.name]}`.substring(1),"base64"),SYSTEM_CONSTANT.SYSTEM_SECRET)
                }catch(ex:any){
                    logger.error(ex,y[c.name]);
                }
            }
        })
        try{
            return new Promise((resolve,reject)=>{
                this.status_update("streamer",id, "created",new Date());
                this._connect(id, config, this.data_update, this.status_update).then(client=>{
                    this.status_update("streamer",id, "connected",new Date());
                    logger.info("Streaming pipeline executed")
                    resolve(client)
                }).catch(err=>{
                    reject(err);
                })
            });
        }catch(ex){
            return Promise.reject(ex);
        }
    }
    //#endregion internal
    public config():(ColumnDefinition|ComplexModel)[]{
        const url = this.parent.filter(x=>x.name==="url")[0] || new ColumnString("url","string",260);
        const topics = this.parent.filter(x=>x.name==="topics")[0] || new ColumnOptions("topics",[]);
        return [ url ,topics,...this.parent.filter(x=>x.name!=="url" && x.name!=="topics")];
    }
    protected abstract _connect( id: string, config :T, data: dataCallback, status: statusCallback): Promise<Streamer<T>>
    abstract id(): string
    abstract prefix():string
    abstract readonly display:string
    data_update: dataCallback
    status_update: statusCallback
}
