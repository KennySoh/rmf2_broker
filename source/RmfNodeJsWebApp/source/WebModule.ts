import fs from "fs"
import express from "express";
import { all_status, Broadcast, getLog, ProtectResponse, WebController } from "@rmf/sharedlibrary";
import { WebApp } from "./WebApp";
import { DbConnection, TableDataDB, DbDriver } from "@rmf/drivers";
import { dataCallback } from "@rmf/drivers/source/streamer/definition";

export abstract class WebModule<S extends string, USER extends ProtectResponse<S>,CONFIG extends KeyValuePair<element_type[]|element_type|null>={}>{

    
    abstract setupSystemDatabase(conn:DbConnection):Promise<void>
    abstract setupWebRoute(app: express.Application):Promise<void>
    abstract get name():string;
    
    private app:WebApp<S,USER>
    protected config : CONFIG;
    protected tables:TableDataDB<any>[]=[];

    websocketReceive?:(data: JSONObject)=>void

    webBroadcast(data:JSONObject,type?:string){
        this.app.websSocketIo(this.name,data,type);
    }
    dataCallback (type: string, id: string, topic:string, host:string, data: JSONObject|JSONArray|element_type[]|element_type |Buffer, timeStamp: Date, noCommit?: boolean){

    }
    statusCallback(type: "streamer" | "publisher" | "notify" | "storage" | "app" | "database", id: string, status: all_status, timestamp: Date) {
        
    }


    SendEvent(type: string, id: string,  data:  Buffer|GENERIC_DATA_TYPE, timestamp: Date ,topic:string[]|null){
        this.app.sendEvent(type,id,data,timestamp,topic);
    }


    addController(ctrl: WebController<S,USER>, protect?:boolean){
        this.app.addWebController(!!protect,()=>ctrl);
    }
    addControllerFunc(ctrl: (app:express.Application)=>WebController<S,USER>, protect?:boolean){
        this.app.addWebController(!!protect,ctrl);
    }

    get SysConnName(){
        return this.app.SysConnName
    }
    get SysConnection(){
        return this.app.SysConnection;
    }
    
    protected constructor(app: WebApp<S,USER>, config: CONFIG){
        this.app = app;
        app.addInitiate(this.setupSystemDatabase.bind(this));
        app.addWebRoute(this.setupWebRoute.bind(this));
        this.config=config;
        app.modules.push(this);

        
    }
    abstract _setup():Promise<void>
    setup():Promise<void>{
        return new Promise((res,rej)=>{
            this._setup().then(()=>{
                res();
            }).catch(rej);
        })
    }
    abstract shutdown():Promise<void>;

    static seed(){
        const logger=getLog("local")
        const seed = process.argv.indexOf("seed");
        const file = process.argv[seed+2]
        const driverName=process.argv[seed+1];
        return new Promise<void>(res=>{
            if(seed>=0){
                logger.debug("....",file)
                const driver = Object.entries(DbDriver.drivers).filter(x=>x[0].toUpperCase()===(driverName||"").toUpperCase())[0];
                if(!driver){
                    logger.debug(Object.keys(DbDriver.drivers).join(", "));
                    res();
                    return ;
                }
                
                const t = TableDataDB.all_avail.filter(x=>!x.isView);

                const u = t.map(a=>{
                    return (driver[1].createSql<any>(a));
                }).join("\n\n");

                if(file){
                    fs.writeFile(file,u, {encoding:"utf-8"},()=>{
                        res();
                    })
                }else{
                    logger.debug(u);
                    res();
                }
            }else{
                res();
            }
        });



        
    }

}
