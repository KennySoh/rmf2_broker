import { getLog, ColumnDefinition, ColumnString, ColumnOptions, ColumnInteger, decrypt, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { AvailCacheTemplate, statusCallback } from "../streamer/definition";
import { PublishInstance } from "./publisher";

export interface PublishConfig extends JSONObject {
    url:string
    polling:number,
    filter:boolean
    topics:string[]
}
const logger=getLog();


const FIX_COL = ["url","subscribed","polling","topic"] ;

export abstract class PublishDriverFactory<T extends PublishConfig>  {

    //#region internal
    readonly parent : ColumnDefinition[];
    static driver : {[key: string]: PublishDriverFactory<any>} = {}
    static instances : {[key:string] : PublishInstance<any>} = {}
    schema: ()=>AvailCacheTemplate;

    protected constructor(status: statusCallback, schema: ()=>AvailCacheTemplate , register:boolean, ...columns:ColumnDefinition[]){
        this.schema = schema;
        var id = this.id();
        var url : [ColumnDefinition|null,ColumnDefinition|null,ColumnDefinition|null,ColumnDefinition|null]=[null,null,null,null];
        var temp = columns.reduce((p:ColumnDefinition[], c)=>{
            if(FIX_COL.indexOf(c.name)>=0){
                if(c.name==FIX_COL[0])url[0] = c;
                if(c.name==FIX_COL[1])url[1] = c;
                if(c.name==FIX_COL[2])url[2] = c;
                return p;
            }
            p.push(c);
            return p;
        },[]);
        if(!url[0]){
            url[0]=new ColumnString("url","string",undefined,false,{required:true});
        }
        if(!url[1]){
            url[1] = new ColumnOptions("subscribed",[],false,undefined);
        }
        if(!url[2]){
            url[2]=new ColumnInteger("polling",false);
        }
        if(!url[3]){
            url[3]=new ColumnOptions("topic",[],false);
        }
        
        
        //de defaultValue:(data, session, mode)=>Promise.resolve({type:"number",value:1000})}
        this.parent = [
            url[0],...temp,url[1],url[2]
        ];
        this.status_callback = status;
        if(register){
            if(id in PublishDriverFactory.driver){
                throw "Publisher driver already exist";
            }
            PublishDriverFactory.driver[id] = this;
        }
    }
    //#endregion internal
    abstract id(): string
    abstract prefix():string
    abstract readonly display:string
    
    protected abstract _create(id: string, config : T, status: statusCallback, driver: PublishDriverFactory <T> ):PublishInstance<T>;

    create(id:string, config : T):PublishInstance<T>{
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
        return this._create(id, config, this.status_callback, this);
    }
    protected status_callback: statusCallback
}