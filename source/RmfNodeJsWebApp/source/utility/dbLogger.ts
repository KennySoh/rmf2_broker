import {Appender,Config,LayoutsParam,LoggingEvent,AppenderFunction, LayoutFunction} from 'log4js'
import { ColumnDate, ColumnString } from "@rmf/sharedlibrary";
import { StreamingEvent } from "./memory_cache";
import { DbConnection, CustomTable, DbDriver } from '@rmf/drivers';
import { DatabaseConfig } from '@rmf/drivers/source/database/utility';
import { getConnectionConfig } from './database';
export const val=0;


class Logger {
    connStr:string
    conn?:DbConnection;
    err:boolean=false;
    entity?:CustomTable;
    inv:NodeJS.Timeout
    busy = false;
    event?:string
    constructor(conn:string, schema:string, table:string,evt?:string){
        this.event = evt;
        this.connStr = conn;
        this.inv=setInterval(() => {
            if(this.buffer.length===0)return;
            this.save().finally(()=>{

            })
        }, 6000);
        if(!conn.length){
            this.err=true;
            return;
        }
        if(this.event){
            const db = getConnectionConfig(conn);
            if(!db)return ;
            const name=`@${this.event||"APP_LOG"}`;
            DbDriver.drivers[db.driver].create(name,db.config ).then(conn=>{
                conn.connect().then(c=>{
                    if(c){
                        this.entity = new CustomTable(name,table,schema,false,true,[
                            new ColumnString("_id",undefined,36,true),
                            new ColumnDate("startTime"),
                            new ColumnString("categoryName","string",256),
                            new ColumnString("level","string",16),
                            new ColumnString("data","multiline")
                        ])
                        this.conn = c;
                    }else{
                        this.err=true;
                    }
                    this.conn = c;
                });
            }).catch((ex)=>{
                console.error(ex);
                this.err=true;
            });
        }
        
    }
    buffer: {_id:string,startTime:Date, categoryName:string, level:string, data:string}[] = [];

    save(){
        return new Promise<void>(Res=>{
           if(this.buffer.length===0 || this.busy)return Res();
           this.busy = true;
           const y=this.buffer.splice(0,this.buffer.length);
           if(this.entity && this.conn){
                y.forEach((a,i)=>{
                    a._id=a._id+(`${i}`.padStart(3,"0"));
                })
                this.conn?.insert(this.entity,...y).then(()=>{
                }).catch(ex=>{
                    console.error(ex);
                }).finally(()=>{
                    this.busy = false;
                });
           }else{
            this.busy = false
           }
        })
    }

    writeLog(loggingEvent:LoggingEvent){
        const x = {_id:`${new Date().getTime()}`, startTime:loggingEvent.startTime, categoryName:loggingEvent.categoryName, level:loggingEvent.level.levelStr, data:
            loggingEvent.data.map(a=>{
                if(typeof a==="object"){
                    if(a instanceof Date)return a.toISOString();
                    return JSON.stringify(a);
                }
                return a ? `${a}` : "null"
            }).join(" ")
        }
        try{
            if(this.event)StreamingEvent.emit(this.event,JSON.stringify(x));
        }catch(ex){
            console.error(ex,x);
        }
        if(this.err){
            this.buffer.splice(0,this.buffer.length);
            return;
        }
        this.buffer.push(x);
        if(this.conn){
            this.save().finally(()=>{})
        }
    }

}

export const myAppenderModule: Appender = {
    type: {
        configure: (config:{connect:string, schema:string, table:string, event?:string}, layout?:LayoutsParam) => {
            /* ...your appender config... */
            const x = new Logger(config.connect,config.schema, config.table,config.event);    

            return x.writeLog.bind(x);
        }
    }
};
