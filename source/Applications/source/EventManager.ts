import { WebApp } from "@rmf/webAppModule";
import express from "express"
import {EventManagerModule} from "@rmf/eventmanager"
import { getLog, initiate, setEnv, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";
import "@rmf/databasedriver"


const port = SYSTEM_CONSTANT.WEB_PORT;
const APP_NAME=SYSTEM_CONSTANT.APP_NAME;

setEnv();

async function start(){
    const web=express();
    const shut = await  initiate(APP_NAME,undefined,undefined,process.env.RMF_LOGGER_HOST);
    const logger=getLog();
    const local = getLog("local");
    const data: dataCallback = (type,id,topic, host,data,time,noCommit)=>{
        //if(EventManagerModule.instance)EventManagerModule.instance.eventCallback(type,id,topic,host,data,time,noCommit);
    }
    const status: statusCallback = (type,id,data,time)=>{
        local.debug("Status Change",type,id,data,time)
    }
    
    const app = await  WebApp.GetWebApp(
        SYSTEM_CONSTANT.DATABASE_CONNECTION, 
        SYSTEM_CONSTANT.STREAM_CONNECTION,
        SYSTEM_CONSTANT.PUBLISH_CONNECTION,
    status,data,web);
    const se = await app.getEventCallback();
    app.addWebModule((app)=>{
        const x = EventManagerModule.create(app,{});
        return x;
    });
    await app.run(port,()=>{
        web.get("/",(a,b)=>{
            b.redirect("/docs")
        });
        logger.debug(APP_NAME+" is running ", port);
        return Promise.resolve();
    })
    
}

start().then(()=>{
})
