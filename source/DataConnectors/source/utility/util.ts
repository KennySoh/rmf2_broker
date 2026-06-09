import { ExtError, getLog } from "@rmf/sharedlibrary";
import express from "express";
const logger=getLog()

export function preocessRequest(resp:express.Response,callback:()=>Promise<any>){
    callback().then(data=>{
        if(data===undefined)return resp.send("Success");
        resp.send(data);
    }).catch((err:ExtError)=>{
        logger.error(err);
        resp.status(err.code).send(err.message);
    })
}

