
import { GetConfigMap, getConnectionConfig, sending, StreamingEvent, UpdateModel, WebApp, WebModule } from "@rmf/webAppModule";
import { getLog, ProtectResponse, Broadcast, SYSTEM_CONSTANT, getGenericConfig, ColumnDefinition, ColumnString, ColumnComplex, ColumnDate } from "@rmf/sharedlibrary";
import { CustomTable, DbConnection, DbDriver, NumberSequence, TableDataDB } from "@rmf/drivers"
import {v4} from "uuid"
import Route from "./route";
import { Application } from "express";
const local=getLog("local")
const logger=getLog();

const SYS_CONFIG=SYSTEM_CONSTANT.SYSTEM_EVENT.SYSTEM_CONFIG_CHANGE

type DataLoggingInterface = {
    uid:string, id:string, type:string, data: JSONObject, timestamp: Date
}

const LOGGER_NAME = "@DATA_LOGGER@";
const LOGGER_SCHEMA = "RMF_LOGGER";

const LOGGER_COLUMN :ColumnDefinition[] = [
    new ColumnString("uid","string",256,true),
    new ColumnString("id","string",256,true),
    new ColumnString("type","string",256,true),
    new ColumnComplex("data",[], false),
    new ColumnDate("timestamp",false)
]


export class TimeSeriesLogger extends TableDataDB<DataLoggingInterface> {
    mode:"day"|"month"|"year"|"" = "";
    internal:string
    static instance:TimeSeriesLogger
    constructor(driver:string, table:string, schema:string,mode:"day"|"month"|"year"|""=""){
        super(driver, `${"---"}`,`${schema}`,false, false, LOGGER_COLUMN);
        this.internal = table;
        this.mode = mode;
        TimeSeriesLogger.instance = this;
    }
    createTable(name:string, conn?:DbConnection){
        return new Promise<void>(rr=>{
            if(this._table===name)return rr();
            const dr = DbConnection.connections[this.driver];
            
            console.log("CREATE2",this._table, name,Object.keys(DbConnection.connections),this.driver);
            (conn ? Promise.resolve(conn) : new Promise<DbConnection>((res,j)=>{
                console.log(this.driver,dr.name);
                dr.connect().then(e=>{
                    res(e);
                }).catch(ex=>{
                    console.error(ex);
                    j(ex);
                })
            })).then(c=>{
                this._table = name;
                try{
                    const sql = dr.driver.createSql(this);
                    c.raw_search(sql,dr.driver.sequence()).then(()=>{
                        if(!conn)return c.close().finally(rr);
                        rr();
                    }).catch(ex=>{
                        console.error(ex);
                        rr();
                    })
                }catch(Ex){
                    rr();
                }
            }).catch(ex=>{
                console.error(ex);
                rr();
            })
        });
    }
    get cuurentTableName():string{
        const d=new Date();
        switch(this.mode){
            case "day": return `${this.internal}-${d.toDateString()}`;
            case "month":return `${this.internal}-${d.getFullYear()}-${d.getMonth()+1}`;
            case "year": return `${this.internal}-${d.getFullYear()}`;
        }
        return this.internal;
    }
    
    
}


export class DataLoggerModule <S extends string,U extends ProtectResponse<S> > extends WebModule<S,U,{conn:string}>  {
    shutdown(): Promise<void> {
        clearInterval(this.inv);
        return (this.connection ? this.connection.close() : Promise.resolve());
    }
    static instance:DataLoggerModule<any,any>
    get name(){return "data_loggers"}
    readonly connectionStr:string;
    connection:DbConnection|null=null;
    logTable = new TimeSeriesLogger(LOGGER_NAME,"RMF_DATA_LOGGER",LOGGER_SCHEMA,"");
    inv:NodeJS.Timeout;
    lastUpdate=0;
    writeData(data:any[]){
        return new Promise<void>((res,rej)=>{
            if(this.connection===null)return rej("error connection");
            const c = this.connection;
            this.logTable.createTable(this.logTable.cuurentTableName,c).finally(()=>{
                this.lastUpdate = new Date().getTime() + 60000;
                c.insert(this.logTable,...data.map(c=>({id:c.id,uid:v4(), data: c,type:c.type, timestamp:new Date(c.timestamp) && new Date()}))).then(()=>res()).catch(rej);
            });
        })
    }

    constructor(app: WebApp<S,U>, config: {conn:string, table:"day"|"month"|"year"|null} ){
        super(app,config)
        this.connectionStr = config.conn;
        DataLoggerModule.instance=this;
        this.inv = setInterval(() => {
            if(this.connection && new Date().getTime() > this.lastUpdate ){
                const c=this.connection;
                this.logTable.createTable(this.logTable.cuurentTableName,c).then(x=>{
                    c.read(this.logTable,{pagination:{page_size:1,current_page:0}}).finally(()=>{});
                });
            }
        }, 60*1000);
        
    }
    dataCallback(type: string, id: string, topic:string, host:string, data: JSONObject|JSONArray|element_type[]|element_type  |Buffer, timeStamp: Date, noCommit?: boolean){
    };

    setupSystemDatabase(conn: DbConnection): Promise<void> {
        return new Promise<void>((res1,rej)=>{
            const dbConfig = getConnectionConfig(this.connectionStr);
            if(!dbConfig)return rej("Error setting logger database");
            dbConfig.name = LOGGER_NAME;
            const dr = Object.entries(DbDriver.drivers).filter(x=>x[0].toLowerCase()===dbConfig.driver.toLowerCase())[0];        
            if(!dr)return rej({code:404,message:"no database driver for loggers"});
            dr[1].create(dbConfig.name,dbConfig.config).then(c=>{
                c.connect().then(a=>{
                    this.connection = a;
                    this.logTable.createTable(this.logTable.cuurentTableName,a).then(x=>{
                        res1();
                    }).catch(ex=>{
                        console.error(ex);
                        res1();
                    })
                }).catch(rej);
            })
        })
    }
    setupWebRoute(app:Application): Promise<void> {
        return new Promise(res=>{
            new Route(app,this.writeData.bind(this),{});
            res();            
        })
    }



    _setup(): Promise<void> {
        StreamingEvent.addListener(SYS_CONFIG,(args:string)=>{
            const cfg:{type:string,id:string,data:{type:string,id:string,host:string,data:KeyValuePair<"insert"|"update"|"delete"> ,"timestamp":number},"time":string,"topic":string,"host":string} = JSON.parse(args);
            
            local.debug("Event Module received, arg",args)
        })


        return Promise.resolve();
    }
    /*
    dataCB(type:string, data: any, ver: "ld"|"raw"|"v2"):KeyValuePair<any>[]{
        const inst=OrionEventDataModel.instance;
        const mp = inst.EventMapping[type];
        if(!mp)throw "no data model defined"
        return mp.map(x=>UpdateModel(x[1],data,ver));
    }*/

    static create<S extends string,U extends ProtectResponse<S>> (app: WebApp<S,U>, config: {conn:string, table:"day"|"month"|"year"|null} ){
        return new DataLoggerModule(app,config);
    }
}

export function seed(broadcast:Broadcast=(()=>{ })){
}