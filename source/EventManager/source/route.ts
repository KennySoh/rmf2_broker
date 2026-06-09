import express from "express";
import { ProtectResponse, WebController, Protection, WebEndPoint, endPoint, getLog, OPTION_DIEARE, ExtError, fixType, QueryParameter, QueryParameterExt, Broadcast } from "@rmf/sharedlibrary";

import { _MATCHING } from "@rmf/webAppModule/source/defiition";


export default class ConnectionRoute<U extends string, T extends ProtectResponse<U>> extends WebController<U,T> {
    broadcast?:Broadcast
    id(): string {
        return "Context Event Adapterr"
    }

    @endPoint("post","/command",{tag:"Commands"})
    send(web: WebEndPoint){
        if(this.broadcast){

            
            this.broadcast("rmf2:to:jobloader","urn:rmf2:to:jobloader:command",{
                command:"start"} ,new Date(),null)
            return "OK";
        }else{
            return "failed"
        }
    }



    constructor(app: express.Router, protect?:KeyValuePair<Protection<U,T>>,broadcast?:Broadcast  ){
        super(app,"/event")
        this.broadcast=broadcast;
        //tableCurdRoute(this,OrionEventDataModel.instance,"event",orionDataModelConfig())
    }
    
}