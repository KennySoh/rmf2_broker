
import { sending, StreamingEvent, UpdateModel, WebApp, WebModule } from "@rmf/webAppModule";
import { Application } from "express";
import Routes from "./route"
import { getLog, ProtectResponse, Broadcast, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";

const local=getLog("local")
const logger=getLog();

const SYS_CONFIG=SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE

export type SEND2PROXY=(data:{data:JSONObject[],pipeline?:string,partial?:boolean} )=>Promise<number|{data:JSONObject[],pipeline?:string,partial?:boolean}>;


export class EventManagerModule <S extends string,U extends ProtectResponse<S> > extends WebModule<S,U,{channel:string}>  {
    buffer:  JSONObject[]=[];
    isBusy = false;
    shutdown(): Promise<void> {
        return Promise.resolve();
    }
    static instance:EventManagerModule<any,any>
    get name(){return "events"}
    sendEvent:Broadcast|null;
    constructor(app: WebApp<S,U>, config: {channel:string},send?:Broadcast,_sendToProxy?:SEND2PROXY ){
        super(app,config)
        this.sendEvent=send||null;
        EventManagerModule.instance=this;
    }
    dataCallback(type: string, id: string, topic:string, host:string, data: null|JSONObject|JSONArray|element_type[]|element_type  |Buffer, timeStamp: Date, noCommit?: boolean){
        if(Buffer.isBuffer(data))return;
        if(type===SYSTEM_CONSTANT.SYSTEM_EVENT_NAME && topic===SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE){
            StreamingEvent.emit(SYS_CONFIG,JSON.stringify({type,id,data,timeStamp,topic,host}));    
        }else{
            if(typeof data!=="object"  )return;
            if(Array.isArray(data) || data instanceof Date)return;
            
            if(this.isBusy || data===null){
                if(data)return this.buffer.push(data);
                if(!this.buffer.length)return;
                this.isBusy = true;
                console.log("CALLING BUFFER",this.buffer.length);
                return this.buffer.splice(0,this.buffer.length).reduce((x,data)=>new Promise<void>(Rr=>{
                    x.finally(()=>{
                        const pipeline:string|undefined = data["@pipeline"] ? `${data["@pipeline"]}` : undefined                  
                        const service = data["@service"] ? `${data["@service"]}` : "/";
                        sending([data],data["@context"] as any,service,pipeline).finally(()=>{
                            Rr();
                        })
                    });
                }),Promise.resolve()).finally(()=>{
                    this.isBusy=false;
                    if(this.buffer.length){
                        this.dataCallback(type,id,topic,host,null,timeStamp);
                    }
                })
            }else{
                this.isBusy = true;
                this.buffer.push(data);
                var o = this.buffer.splice(0,this.buffer.length);
                o.reduce((x,dd)=>new Promise<void>(Rr=>{
                    x.finally(()=>{
                        const pipeline:string|undefined = dd["@pipeline"] ? `${dd["@pipeline"]}` : undefined
                        const service = dd["@service"] ? `${dd["@service"]}` : "/";

                        sending([dd],dd["@context"] as any,service,pipeline).finally(()=>{
                            Rr();
                        })
                    });
                }),Promise.resolve()).finally(()=>{
                    this.isBusy=false;
                    if(this.buffer.length)this.dataCallback(type,id,topic,host,null,timeStamp);
                })
                
                
                
            }
        }
        local.debug("Data Change",type,id,data,host,timeStamp);
    };

    setupSystemDatabase(conn: any): Promise<void> {
        return new Promise<void>((res1,rej)=>{
            res1();
        })
    }
    setupWebRoute(app: Application): Promise<void> {
        return new Promise(res=>{
            new Routes(app,undefined,this.SendEvent||undefined);
            res();            
        })
    }



    _setup(): Promise<void> {
        StreamingEvent.addListener(SYS_CONFIG,(args:string)=>{
            const cfg:{type:string,id:string,data:{type:string,id:string,host:string,data:KeyValuePair<"insert"|"update"|"delete"> ,"timestamp":number},"time":string,"topic":string,"host":string} = JSON.parse(args);
            
            local.debug("Event Module received, arg",args)
        })


        return Promise.resolve();
    }
    /*
    dataCB(type:string, data: any, ver: "ld"|"raw"|"v2"):KeyValuePair<any>[]{
        const inst=OrionEventDataModel.instance;
        const mp = inst.EventMapping[type];
        if(!mp)throw "no data model defined"
        return mp.map(x=>UpdateModel(x[1],data,ver));
    }*/

    static create<S extends string,U extends ProtectResponse<S>> (app: WebApp<S,U>, config: Partial<{post:Broadcast, channel:string}> ){
        return new EventManagerModule(app,{  channel:config.channel||"@APP_LOG"},config.post);
    }
}

export function seed(broadcast:Broadcast=(()=>{ })){
}