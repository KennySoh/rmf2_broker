import {  DbConnection, getData, DbDriver } from "@rmf/drivers";
import { WebModule, WebApp } from "@rmf/webAppModule";
import Model from "./entities"
import {Application} from "express"
import ConnectionRoute from "./routes";
import {DatabaseConnection} from "./entities/system"

import { Broadcast, getLog, ProtectResponse, sequential } from "@rmf/sharedlibrary";
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";



const appLog=getLog();

export default class DataConnectModule<S extends string,U extends ProtectResponse<S>> extends WebModule<S,U,{}>{
    private route?:ConnectionRoute<S,U>
    shutdown(): Promise<void> {
        if(this.route)return this.route.shutdown();
        return Promise.resolve();
    }
    get name(){return "database"}
    
    constructor(app: WebApp<S,U>){
        super(app,{})
        Model((type,id,data,timestamp,topic)=>app.sendEvent(type,id,data,timestamp,topic));
    }
    setupSystemDatabase(conn: DbConnection): Promise<void> {
        return new Promise<void>((res1,rej)=>{
            conn.read(DatabaseConnection.instance,{criteria:{key:"active",doc:{key:"$eq",doc:1}}}).then(dbCon=>{
                appLog.info("DB MODEL 01");
                (dbCon.count===0?Promise.resolve():Promise.all(dbCon.data.map(e=>new Promise<void>(res=>{
                    const dr = DbDriver.drivers[e.type];
                    
                    if(!dr){ 
                        appLog.error( `<${e.type}> from <${e.id}> is not defined` );
                        return res();
                    }
                    const cfg = getData<DatabaseConfig>(dr.config(),e.config);
                    dr.create(e.id,cfg).then(()=>{
                        appLog.log(`<${e._id}> connection is registered`)
                    }).catch((err)=>{
                        appLog.error("Unable to get database connection module "+e.id);
                    }).finally(()=>{
                        res();
                    })
                })))).then(()=>res1()).catch(rej);
                
            })
        });
    }
    setupWebRoute(app: Application): Promise<void> {
        return new Promise(res=>{
            
            this.route = new ConnectionRoute(app)
            res();
        });
    }
    _setup(): Promise<void> {
        return Promise.resolve();
    }
    static create<S extends string,U extends ProtectResponse<S>>  (app: WebApp<S,U>, config: {}){
        return new DataConnectModule(app);
    }
}

export function seed(b:Broadcast=()=>{ }){
    Model(b);
}