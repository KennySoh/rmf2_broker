/*export {ColumnBase, ColumnBoolean, ColumnComplex,ColumnDate,ColumnDefinition,ColumnDropdown,ColumnFile,
    ColumnFloat,ColumnInteger,ColumnMeta,ColumnOptions,ColumnString,ComplexArray,ComplexModel
  } from "./column_type"
export {initiate, warn, debug, development_debug, Logger, } from "./logger"
export {
    replaceAll,encrypt,decrypt, sequential, isGroupFilter, isDictionary, isElement,
    getDateTimeStr,getClassName, find, get_filter
} from "./utility"
export {serve_file, iController} from "./controller"

export {ExtError, OP, COMPARE_OPERATOR, all_status,SIMPLE_ELEMENT, SIMPLE_ELEMENT_LIST} from "./definition"*/

import { all_status } from "./definition"
import { getLog } from "./logger"
import { find, replaceAll, } from "./utility"
import {hostname} from "os"

export * from "./column_type"
export * from "./logger"
//export * from "./controller"
export * from "./WebController"
export * from "./definition"
export * from "./utility"
export * from "./swaggerUtil"
export * from "./global"
export * from "./protection"

const logger=getLog();

process.on('unhandledRejection', function(err, promise) {
  logger.error('Unhandled rejection (promise: ', promise, ', reason: ', err, ').');
});

export type Broadcast = (type: string, id: string,  data:  Buffer|GENERIC_DATA_TYPE, timestamp: Date ,topic:string[]|null)=>void



export function setEnv(){
  let pp:KeyValuePair<string|undefined> = process.env;
  let ok=true;
  do{
      const qq=Object.entries(pp);
      ok=true;
      const oo=Object.entries(pp).reduce((x:KeyValuePair<string>,y)=>{
          qq.forEach((a,b)=>{
              const m= !find(y[1]||"","${"+a[0]+"}");
              ok=ok && m
              y[1]=replaceAll(y[1]||"","${"+a[0]+"}",a[1]||"");
          })
          if(y[1]!==undefined){
            x[y[0]]=y[1];
            process.env[y[0]]=y[1];
          }
          return x
      },{})
      pp=oo;
  }while(!ok)
}


setEnv();
export const SYSTEM_CONSTANT = {
  DB_SCHEMA: process.env.SCHEMA || "SYSTEM",
  DATABASE_CONNECTION : process.env.SYSTEM_DB||"",
  LOGGER_CONNECTION: process.env.LOGGING_DATABASE||"",
  STREAM_CONNECTION   : process.env.SYSTEM_LISTEN||"",
  PUBLISH_CONNECTION   : process.env.SYSTEM_PUBLISH||"",
  HOST : hostname(),
  SYSTEM_SECRET:"jsncwq8r3qcdsaj1XSW",

  LOGGER_EVENT : "@DATA_LOGGER@",

  SYSTEM_DB_NAME : "@SYSTEM@",
  SYSTEM_EVENT_NAME : "@SYSTEM@",
  APP_NAME : process.env.APP_NAME||"RMF_SERVICE",
  WEB_PORT: parseInt(process.env.PORT||"4299"),

  QUEUE_SIZE : {
    default: 1000
  },

  SYSTEM_EVENT:{
    SYSTEM_CONFIG_CHANGE : "@SYSTEM_CONFIG@",//Data model change
    SYSTEM_EVENT:"@SYSTEM@"
  }
} as const

