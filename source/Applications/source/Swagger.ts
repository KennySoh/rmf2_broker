import "@rmf/databasedriver"

import { myAppenderModule, WebApp, StreamingEvent } from "@rmf/webAppModule";
import express from "express"
import {SwaggerModule} from "@rmf/broker-swagger"
import { getLog, initiate, setEnv, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";

const port = parseInt(process.env.PORT||"4200");


const APP_NAME = "DeveloperConsole"

setEnv();


async function start(){
    const web=express();
    const LOG = {
        connect:process.env.APP_LOG_DATABASE||"",
        schema:"",
        table:"rmf_app_log",
        appender:myAppenderModule,
        event:"@APP_LOG@"
    }
    
    await initiate(APP_NAME,undefined,undefined,LOG);
    const logger=getLog();
    const local = getLog("local")

    const data: dataCallback = (type,id,topic, host,data,time)=>{

    }
    const status: statusCallback = (type,id,data,time)=>{
        local.debug("NEW STATUS",type,id,data,time)
    }
    
    const app=await WebApp.GetWebApp(SYSTEM_CONSTANT.DATABASE_CONNECTION, 
        SYSTEM_CONSTANT.STREAM_CONNECTION,
        SYSTEM_CONSTANT.PUBLISH_CONNECTION,status,data,web);
    await app.getEventCallback();
    app.addWebModule((app)=>SwaggerModule.create(app,LOG));
    await app.run(port,()=>{
        
        logger.debug(APP_NAME+" is running ", port);
        return Promise.resolve();
    });
}

start().then(()=>{
});