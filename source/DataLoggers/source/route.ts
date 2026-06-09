
import { ProtectResponse, WebController, Protection, Broadcast, ColumnDefinition, ColumnComplex, ColumnDate, ColumnString, endPoint, WebEndPoint, body, ComplexArray, isSimpleModel, param } from "@rmf/sharedlibrary"
import { _MATCHING_O } from "@rmf/webAppModule/source/defiition"
import express from "express"
import { TimeSeriesLogger } from ".";


export default class ConnectionRoute<U extends string, T extends ProtectResponse<U>> extends WebController<U,T> {

    id(): string {
        return "Data Logger Route"
    }
    write:(data:any[])=>Promise<void>;
    constructor(app: express.Router, write: (data:any[])=>Promise<void>, protect?:KeyValuePair<Protection<U,T>>){
        super(app,"/logger")
        this.write = write;
    }

    @param("type","string",{required:true})
    @body({ type:"object",subType:{data:{type:"array",subType:{},mode:"",name:""}},name:"",mode:""})
    @endPoint("post","/insert")
    writeData(web:WebEndPoint<{},{type:string},{},{url:string,mode:"keyvalue",context:KeyValuePair<boolean>, data:any[]}>){
        console.log(web.param.type,web.body);
        if(web.body?.data){
            return this.write(web.body.data||[]);
        }return Promise.resolve("failed");
    }
    
    @param("type","string",{required:true})
    @endPoint("get","/query")
    read(web:WebEndPoint<{},{type:string},{},{}>){
        return TimeSeriesLogger.instance.read({criteria:{key:"type",doc:{key:"$like",doc:`%${web.param.type}%`}}});
    }

}