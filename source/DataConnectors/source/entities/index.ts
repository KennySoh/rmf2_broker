
import { Broadcast } from "@rmf/sharedlibrary";
import {/* DatabaseDetails, DatabaseTasks, */ DatabaseConnection, DatabaseStatus, ProxyRequest, SavedQuery } from "./system";


export default function GetModel(broadcast:Broadcast){
    const model = {
        DatabaseConnection:new DatabaseConnection(broadcast),
        SavedQuery: new SavedQuery(broadcast),
        DatabaseStatus:new DatabaseStatus(broadcast),
        ProxyRequest:new ProxyRequest(broadcast)
    }
    return model;
}


