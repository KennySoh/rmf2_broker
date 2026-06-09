import { StreamerDriver } from "./streamer";
import {PublishDriver} from "./publisher_driver"
import { dataCallback, statusCallback, AvailCacheTemplate } from "@rmf/drivers/source/streamer/definition";
export function name(){return "rabbitmq"};
export function filename() { return __dirname};

export function streamer(dataCB: dataCallback, status: statusCallback, register:boolean): Promise<StreamerDriver>{
    return new Promise((res,rej)=>{
            try{
                res(new StreamerDriver(dataCB, status,register));
            }catch(ex){
                rej(ex);
            }
        });
}

export function publisher(schema:()=>AvailCacheTemplate, status:statusCallback, register:boolean): Promise<PublishDriver>{
    return new Promise((res,rej)=>{
        try{
            res(new PublishDriver( schema, status, register));
        }catch(ex){
            rej(ex);
        }
    })

}
