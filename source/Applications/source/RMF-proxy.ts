import { MemoryCache, StreamingEvent, WebApp } from "@rmf/webAppModule";
import express from "express"
import OrionV2 from "@rmf/orion"
import {getLog, initiate, setEnv, SYSTEM_CONSTANT} from "@rmf/sharedlibrary"
import { dataCallback, statusCallback } from "@rmf/drivers/source/streamer/definition";
import "@rmf/databasedriver"

const port = process.env.PORT_RMF_PROXY?.length? parseInt(process.env.PORT_RMF_PROXY) : 4000;

const APP_NAME = "PROXY_SERVER"



setEnv();




async function start(){
    await initiate("connector",undefined,undefined,process.env.RMF_LOGGER_HOST);
    const local = getLog("local")
    const network=getLog();
    const data: dataCallback = (type,id,topic,host, data,time)=>{
        //StreamingEvent.emit("@EVENT",JSON.stringify({type,id,data,time,topic,host}));
        local.debug("NEW DATA",type,id,data,time,topic, host)
    }
    const status: statusCallback = (type,id,data,time)=>{
        local.debug("NEW STATUS",type,id,data,time)
    }
    
    const web=express()
    const app = await  WebApp.GetWebApp(SYSTEM_CONSTANT.DATABASE_CONNECTION, 
        SYSTEM_CONSTANT.STREAM_CONNECTION,
        SYSTEM_CONSTANT.PUBLISH_CONNECTION,status, data, web);
    const eventCallback = await app.getEventCallback();
    
    app.addWebModule((app=>OrionV2.create(app,{},{})));
    
    await app.run(port,()=>{
        web.get("/",(a,b)=>{
            b.redirect("/docs")
        });
        
        network.debug(APP_NAME+" is running ", port);
        return Promise.resolve();
    })
}

start().then(()=>{
})