import { DATA_SINK } from "..";

const master = `http://${process.env.HOST_NGSI_LD}:${process.env.PORT_NGSI_LD}`


export function ngsi_v2_post_entities(data:{id:string,type:string}& KeyValuePair<{type?:string, value:number|string,metadata?:any}>, sink:DATA_SINK, isKeyValue?:boolean){
    return new Promise<KeyValuePair<any>>(res=>{
        const isRaw =  (sink.type==="event" || sink.type==="keyvalue");
        if((sink.type==="v2" && !isKeyValue) || isRaw)return res(data);
        if(isRaw){
            return res(isKeyValue ? data : Object.entries(data).reduce((p:any,x)=>{
                if(x[0]==="id" || x[0]==="type")return p;
                p[x[0]]=x[1].value
                return p;
            },{id:data.id,type:data.type}));
        }
        const val = isKeyValue ?  Object.entries(data).reduce((p:any,c)=>{
            p[c[0]]= c[0]==="id" || c[0]==="type" ? c[1] : {value: c[1].type==="DateTime"?{
                "@type":"Date-Time","@value":c[1].value
            }: c[1]};
            return p;
        },{})  : data;
        if(sink.type==="v2")return res(val);
        const v = Object.entries(data).reduce((p:any,c)=>{
            p[c[0]]=Object.entries(c[1].metadata||{}).reduce((x:any,y:[string,any])=>{
                x[0] = y[1].value||y[1];
                return x;
            },{type:c[1].type?.startsWith("geo:")?"GeoProperty":"Property",value:c[1].value}) ;
            return p;
        },{});
        v.id = data.id;
        v.type=data.type;
        return res(v);
    })
}
export function ngsi_v2_update(id:string, data: KeyValuePair<{type?:string, value:number|string,metadata?:any}>, sink:DATA_SINK,service?:string, isKeyValue?:boolean, method?:"PUT"|"PATCH"|"POST"){
    return new Promise<any>(res=>{
        if(sink.type==="v2" || sink.type==="ld" || method==="PUT"){
            return ngsi_v2_post_entities(data as any,sink,isKeyValue).then(val=>{
                delete val.id;
                delete val.type;
                res(val);
            });
        }
        fetch(`${master}/ngsi-ld/v1/${encodeURIComponent(id)}?options=keyValues`,{
            method:"get",
            headers:Object.assign({},{"content-type":"application/json"},service?{"NGSILD-Path":service}:{}) as any
        }).then(op=>{
            op.json().then(x=>{
                const cur = isKeyValue ? data : Object.entries(data).reduce((p:any,c)=>{
                    p[c[0]]=c[1].value;
                    return p;
                },{})
                res(Object.assign(x,cur));                
            }).catch(()=>res({}));
        })
    })
}
export function ngsi_v2_update_attr(id:string,attr:string, data: {type?:string, value:number|string,metadata?:KeyValuePair<any>}, sink:DATA_SINK,service?:string){
    return new Promise<any>(res=>{
        
        if(sink.type==="v2"){
            return res({value:data.value, metadata: data.metadata||{observedAt:new Date().toISOString()}});
        };
        if(sink.type==="ld"){
            return res(Object.entries(data.metadata||{}).reduce((p:any,c)=>{
                if(c[0]==="value")return p;
                p[c[0]] = c[1].type==="DateTime"? {"@type": "Date-Time","@value":c[1].value} : c[1];
                return p;
            },{observedAt:new Date().toISOString(), value: (data.type==="DateTime"?{"@type":"Date-Time","@value":data.value  }: data.value)}));
        }
        fetch(`${master}/ngsi-ld/v1/${encodeURIComponent(id)}?options=keyValues"`,{
            method:"get",
            headers:Object.assign({},{"content-type":"application/json"},service?{"NGSILD-Path":service}:{}) as any
        }).then(op=>{
            op.json().then(x=>{
                return res(Object.assign(x,{[attr]:data.value}));
            }).catch(()=>res({}));
        })
    })
}
