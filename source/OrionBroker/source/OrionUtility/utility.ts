import { isElement, LD_NATIVE, NATIVE_ELEMENT_TYPE, NATIVE_OBJECT, NGSI_LD_ATTR, NGSI_LD_INTERFACE, NGSI_RAW_INTERFACE, NGSI_V2_ATTR, NGSI_V2_INTERFACE, NGSI_V2_POSITION } from "@rmf/sharedlibrary";
import {getLD, getNativeType, getV2Type} from "@rmf/webappmodule"

export function rawTold(data:NGSI_RAW_INTERFACE){
    return Object.entries(data).reduce((p:NGSI_LD_INTERFACE,c)=>{
        if(c[0]!=="id" && c[0]!=="type"){
            const k=c[0];
            p[k]=getLD(c[1],undefined);
        }
        return p;
    },{id:data.id, type: data.type} as NGSI_LD_INTERFACE);
}


export function ld2raw(data:NGSI_LD_INTERFACE):KeyValuePair<[number,number][]|[number,number][][]|[number,number][][][]| NATIVE_ELEMENT_TYPE|null>{
    return Object.entries(data).reduce((p:KeyValuePair<[number,number][]|[number,number][][]|[number,number][][][]| NATIVE_ELEMENT_TYPE|null>,c)=>{
        switch(c[0]){
            case "type":
            case "id": return p;
            default:
                switch(c[1].type){
                    case "Relationship":
                    case "Property":
                        if(isElement(c[1].value)){
                            p[c[0]]=c[1].value;
                            return p;
                        }
                        if(Array.isArray(c[1].value)){
                            const u = c[1].value;
                            p[c[0]] = u.map<serializable|NATIVE_OBJECT>(x=>{
                                if(isElement(x))return x;
                                if(x["@type"]) return x["@value"] as string;
                                return x as NATIVE_OBJECT;
                            }) as serializable[] | NATIVE_OBJECT[];
                            return p;
                        }
                        const tt  = c[1].value;
                        if(tt["@type"]){ 
                            const d = tt["@value"]
                            p[c[0]] = tt["@type"]==="DateTime" || tt["@type"]==="Date-Time" ? new Date(`${d}`).toString() : null; 
                            return p;
                        }
                        p[c[0]]=tt;
                        return p;
                    case "GeoProperty":
                        const y=c[1].value;
                        p[c[0]]=y.coordinates
                        return p;
                }

        }
        return p;
    },{id:data.id,type:data.type});
}

export function ld2v2(data:NGSI_LD_INTERFACE){
    return Object.entries(data).reduce((p:KeyValuePair<NGSI_V2_ATTR>,c)=>{
        const k=c[0]
        switch(k){
            case "type":
            case "id": return p;
            default:
                switch(c[1].type){
                    case "Relationship":
                    case "Property":
                        const ya=c[1].value
                        switch(typeof ya){
                            case "bigint":p[k] = {type:"Number",value: Number(ya)};break;
                            case "number":p[k] = {type:"Number",value: ya};break;
                            case "string":p[k] = {type:"Text",value:ya};break;
                            case "boolean":p[k] = {type:"Boolean",value:ya};break;
                            case "object": if(Array.isArray(ya)){
                                const u=ya.map(x=>{
                                    if(isElement(x))return x;
                                    if(x["@type"]){
                                        return x["@value"];
                                    }
                                    return x as NATIVE_OBJECT;
                                }) as NATIVE_OBJECT[]|serializable[]
                                p[k]= {type:"List", value : u};break;
                            }
                            if(ya["@type"]==="Date-Time" || ya["@type"]==="DateTime"){
                                p[k] = {type:"DateTime",value: ya["@value"].toString()}
                            }
                            if(ya["@type"]==="NULL"){
                                p[k] = {type:"Null"}
                            }

                        }
                        return p;

                    case "GeoProperty":
                        const y=c[1].value.coordinates;
                        if(Array.isArray(y) && y.length){
                            const m=y[0],n=y[1];
                            if(Array.isArray(m)){
                                const x = m[0];
                                if(Array.isArray(x)){
                                    const t=x[0];
                                    if(Array.isArray(t)){
                                        p[k] = {type:"MultiPolygon",coordinates:y as [number,number][][][] } ; 
                                    }else{
                                        p[k] = {type:"MultiLineString",coordinates:y as [number,number][][] } ;        
                                    }
                                }else{
                                    p[k] = {type:"LineString",coordinates:y as [number,number][] } ;    
                                }
                            }else{
                                p[k] = {type:"Point",coordinates:[y[0],y[1]] as [number,number] } ;
                            }
                            
                        }
                        return p;
                }
        }
        return p;
    },{id:data.id, type: data.type} as any);
}
