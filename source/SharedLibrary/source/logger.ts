import { getLogger, Configuration,configure, Logger as LL, addLayout, LoggingEvent, Appender, AppenderModule} from "log4js";
import { setEnv } from ".";
import os from "os"
import {shutdown} from "log4js"
export let loggers : LL | undefined = undefined
let consoleAlways: boolean = false;

export const REDIS_LOG_CHANNEL="@APP_LOG"

enum COLOR_MAP  {
    trace = "37m",
    debug = "32m",
    info  = "36m",
    warn  = "33m",
    error = "31m",
    fatal = "35m"
}

type LEVEL = keyof typeof COLOR_MAP

function _log (color: string, logger:LL | undefined, level: LEVEL, message:any,  ...value: any[]): void{   
    if(logger && level && logger[level]){
       logger[level](message, value);
       if(!consoleAlways)return;
    }
    var temp = message + " "+ value.join(" ");
    process.stdout.write([color, temp, '\x1b[0m'].join("")+"\n");
}
export function trace(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["trace"]}`,loggers,"trace", message, ...value);
}
export function debug(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["debug"]}`,loggers,"debug", message, ...value);
}
export function info(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["info"]}`,loggers,"info", message, ...value);
}
export function warn(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["warn"]}`,loggers,"warn", message, ...value);
}
export function error(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["error"]}`,loggers,"error", message, ...value);
}
export function fatal(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["fatal"]}`,loggers,"fatal", message, ...value);
}

export function development_debug(message : any, ...value : any[]){
    _log(`\x1b[${COLOR_MAP["fatal"]}`,loggers,"fatal", message, ...value);
}

var applicationId=process.env.APP_NAME;
var run=false;
var isClient:boolean=true;

export function  getLog(id?:string){
    const y =  (isClient && (!id || id==='default') ) ? process.env.APP_NAME || applicationId :  (id||"default");
    return getLogger(y)
}
const host = os.hostname();

export function initiate ( _applicationId : string, filename?: string|{
    maxLogSize: number,
    backups: number,
    compress: boolean,
    fileName:string
    consoleAlways:boolean
}, level?: LEVEL, mainLog?:string|{
    connect:string, schema:string, table:string, event?:string, appender:Appender
}|{appender:undefined}  ):Promise<Function> {
    if(run)return Promise.resolve(shutdown);
    run=true;
    setEnv();
    applicationId=_applicationId||""
    isClient = typeof mainLog==="string";
    

    return new Promise(res=>{
        addLayout('json', function(config) {
            return function(logEvent) { 
                const u=  JSON.stringify(Object.assign({},logEvent)); 
                
                return u;
            }
        });
        const appenders = typeof mainLog==="string" ?  ["local","network"]: ["default"] ;
        if(filename || typeof mainLog!=="string")appenders.push("file");
        const ap = (typeof mainLog==="string" || mainLog===undefined || mainLog.appender===undefined) ? {}: {type:mainLog.appender.type,connect:mainLog.connect, schema:mainLog.schema, table: mainLog.table, event: mainLog.event};
        let cfg : Configuration ={
            appenders: { 
                local: {type:"console", layout:{type:"coloured"}},
                default :  (typeof mainLog==="string" || mainLog===undefined) ? {type:"console"} : Object.assign(ap||{}),
                network: isClient ? { type: "tcp", host: mainLog  } :  {type: "tcp-server", host: "0.0.0.0" }
            },
            categories: { 
                [applicationId||""]: { appenders: appenders, level :"ALL", } ,
                default: { appenders: appenders, level :"ALL", } ,
                local: { appenders: ["local"], level :"ALL", } 
            }    
        }
        
        if(filename || typeof mainLog!=="string"){
            
            filename = filename || "/home/node/application.log"
            console.log("SETTING LOG",filename)
            const f = typeof filename==="string"? {
                maxLogSize: 1024*1024*3,
                backups: 3,
                compress: false,
                fileName:filename.startsWith("@")?filename.substring(1):filename,
                consoleAlways:filename.startsWith("@")
            }: filename;
            cfg.appenders["file"]= { type: 'file', layout: { type: "basic" } ,filename: f.fileName, maxLogSize: f.maxLogSize, backups:f.backups, compress:f.compress};
        }
        if(mainLog)console.info("Application log will be sent to ",mainLog);
        try{
        configure(cfg);
        }catch(ex){
            console.error(ex);
        }
        loggers = getLog();
        return res(shutdown);
    });
}
