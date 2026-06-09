import { MemoryCache, TableRoute, WebApp } from "@rmf/webAppModule";
import express from "express"
import { DataLoggerModule } from "@rmf/data-loggers"
import {getLog, initiate, setEnv, SYSTEM_CONSTANT} from "@rmf/sharedlibrary"
import { dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";

import "@rmf/databasedriver"

const port = process.env.PORT?.length? parseInt(process.env.PORT) : 4000;



const data: dataCallback = (type,id,topic,host, data,time)=>{
}
const status: statusCallback = (type,id,data,time)=>{
}

const APP_NAME = "DatabaseConnector"
setEnv();



async function start(){
    await initiate(APP_NAME,undefined,undefined,process.env.RMF_LOGGER_HOST);
    const local = getLog("local");
    const network = getLog();
    const web=express()
    try{
        const app = await  WebApp.GetWebApp( SYSTEM_CONSTANT.DATABASE_CONNECTION, 
            SYSTEM_CONSTANT.STREAM_CONNECTION,
            SYSTEM_CONSTANT.PUBLISH_CONNECTION,status, data, web);
        const eventCallback = await app.getEventCallback();
        
        
        app.addWebModule((app=>DataLoggerModule.create(app,{conn: SYSTEM_CONSTANT.LOGGER_CONNECTION,table:null})));
        //app.addWebModule((app=>OrionV2.create(app,{ORION_ROOT:CONTEXT_BROKER},eventCallback||undefined)));
        //app.addWebController(true,(app=>new TableRoute(app,Model.DatabaseConnection)));
        
        await app.run(port,()=>{
            web.get("/",(a,b)=>{
                b.redirect("/docs")
            });
            
            network.debug(APP_NAME+" is running ", port);
            return Promise.resolve();
        })
    }catch(ex){
        network.error(ex);
        return Promise.reject();
    }
}

start().then(()=>{
}).catch((err)=>{
    
})