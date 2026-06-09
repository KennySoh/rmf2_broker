import {AllObject, ComplexArray, ComplexModel, ComplexObject, ParameterModel, QueryParameter, QueryParameterExt, RESPONSE, SimpleObject, SWAGGER, SWAGGER_ELEM, SWAGGER_TYPE, VALID_CODE, WebController, WebEndPoint} from "@rmf/sharedlibrary"
import { TableDataDB } from "./data_table";

function getDM(col:(ParameterModel|ComplexArray)[],cfg?:KeyValuePair<"del"|SimpleObject|ComplexObject|QueryParameterExt<any>|QueryParameter<any>>){
    const y= col.reduce((p:KeyValuePair<SimpleObject|ComplexObject|QueryParameterExt<any>| QueryParameter<any>>,c)=>{
        if(cfg && cfg[c.name]==="del")return p;
        
        switch(c.type){
            case "complexArray":
                p[c.name]={name:c.name,type:"array",subType:getDM(c.child.child),mode:undefined};
                return p;
            case "arrayModel":
                p[c.name]={name:c.name,type:"array",subType:{},mode:undefined}
                return p;
            case "complex":
                p[c.name]={name:c.name,type:"object",subType:getDM(c.options),mode:undefined}
                return p;
            case "complexModel": 
                p[c.name]={name:c.name,type:"object",subType:getDM(c.child.child||[]),mode:undefined}
                return p;
            case "options":{
                p[c.name]= {
                    name:c.name, type: "strarray", enum: c.options||[], subType:"string"
                }
                return p;
            }
            
            case "string":
            default:p[c.name] ={
                name:c.name, type: c.type==="date"|| c.type==="dropdown"||c.type==="string"?"string":c.type, example:c.type==="date"?new Date().toISOString():undefined
                };
        }
        
        return p;
    },{});
    return Object.assign(y,Object.entries(cfg||{}).reduce((p:KeyValuePair<SimpleObject|ComplexObject|QueryParameterExt<any>| QueryParameter<any>>,c1)=>{
        if(c1[1]==="del")return p;
        const c=c1[1];
        if(c.mode==="anyOf" || c.mode==="oneOf"){
            p[c1[0]] = c1[1];
            return p;
        }else{
            if((c as SimpleObject).subType){
                const u = c as SimpleObject;
                p[c1[0]] = u;
                return p;
            }
            p[c1[0]] ={
                name:c1[0], type: c.type==="date"|| c.type==="dropdown"||c.type==="string"?"string":c.type, example:c.type==="date"?new Date().toISOString():undefined
            };
        }
        return p;
    },{}));
}


interface UpdateCallback<T extends DataSchema,Outcome extends DataSchema = T, I extends JSONObject|JSONArray|DataSchema={}> {
    pre?:(data:I,c:WebEndPoint<any,any,any,any>)=>Promise<Partial<T>|null>,
    callback?:(data:T,req:any)=>Promise<Outcome>,
    sync?:KeyValuePair<"del"|ComplexObject|SimpleObject|QueryParameterExt<any>|QueryParameter<any>>
    ret?:RESPONSE[]
    query?:QueryParameter<any>[]
}
interface qCallback{
    query?:QueryParameter<any>[]
    out?: KeyValuePair<SimpleObject|ComplexObject|QueryParameterExt<any>| QueryParameter<any>|"del"> ,
    ret?:RESPONSE[]
}

interface IDCallback<T extends DataSchema> extends qCallback {
    callback?:(data:T|null,req:WebEndPoint<any,any,any,any>)=>Promise<any>
}
interface QueryCallback<T extends DataSchema>  extends qCallback{
    callback?:(data:T[]|null,req:WebEndPoint<any,any,any,any>)=>Promise<any>
}

export interface CURD_CALLBACK<T extends DataSchema,U extends DataSchema, I extends JSONObject|JSONArray|DataSchema={}>  {
    query?:QueryCallback<T>,
    id?:IDCallback<T>
    insert?:UpdateCallback<T,U,I>,
    update?:UpdateCallback<T,U,I>,
    del?:UpdateCallback<T,U,{id:string}>
    tag?:string
}

const sysCol = ["CreationTime","UpdateTime","CreatedBy","UpdatedBy"];
export function tableCurdRoute<T extends DataSchema,U extends DataSchema, I extends JSONObject|JSONArray|DataSchema={}>(ctrl: WebController<any,any>, entity: TableDataDB<T>,alias?:string, callback?: CURD_CALLBACK<T,U,I>, mode?:string ){
    mode = (mode || "CURDI").toUpperCase() ;
    const name = alias || entity.table;

    function merge( cur: {[
        key:string
    ]: [ KeyValuePair<  {description?:string,response:string|AllObject<SWAGGER_ELEM>} > , string]
    }, resp?:RESPONSE[]) :  {[
        key :string
    ]: [ KeyValuePair<  {description?:string,response:string|AllObject<SWAGGER_ELEM>} > , string]
    } {
        return (resp||[]).reduce((p,r)=>{
            const data = p[`${r.code}`]||[{},null];
            const header = (r.header?.length ? r.header :"application/json") &&  (typeof r.content==="string" ? "text/plain" : "application/json" ) 
            data[0][header.length?header:"application/json" ]  = {
                description: undefined,
                response: r.content
            }

            p[`${r.code}`] = data;
            return p;
        },cur)
    }

    const skipCol = (entity.TableType==="SYSTEM" ? sysCol : []).reduce((p:KeyValuePair<string>,c)=>{
        p[c]="1";
        return p;
    },{})
    if(mode.indexOf("R")>=0){
        ctrl.addRoute<{},{},{sys?:boolean}>(`/${name}`,"get",(data)=>{
            return new Promise((res,rej)=>{
                entity.read({},undefined,data.query.sys).then(x=>{
                    if(callback?.query?.callback){
                        callback.query.callback(x.data,data).then(res)
                    }else{
                        res(x.data);
                    }
                }).catch(rej);
            });
        },{
            deprecated:false,
            tag:callback?.tag || ( "Data Entity "+entity.table), operationId:`${Math.random()}`,
            query:callback?.query?.query,response:merge( {200:[{
                ["application/json"]:{
                    description:undefined,
                    response:{
                        name:`model-${entity.table}${callback?.query?.query?"-query":""}`,
                        subType: Object.entries(Object.assign(getDM(entity.columns),callback?.query?.out||{})).reduce((p:KeyValuePair<ComplexObject|SimpleObject|QueryParameterExt<any>| QueryParameter<any>>,c)=>{
                            if(c[1]!=="del")p[c[0]]=c[1];
                            return p;
                        },{}),
                        mode:undefined,
                        type:"array"
                    }
                }
            },""]} ,callback?.query?.ret||[]),
        });
    }
    if(mode.indexOf("I")>=0){
        ctrl.addRoute<{},{id:string},{sys?:boolean}>(`/${name}`,"get",(data)=>{
            return new Promise((res,rej)=>{
                entity.read({criteria:{key:"id",doc:{key:"$eq",doc:data.param.id}}},undefined,data.query?.sys).then(x=>{
                    if(!x.data[0])return rej({code:404,message:"id not found"});
                    if(callback?.id?.callback){
                        callback.id.callback(x.data[0],data).then(res).catch(rej)
                    }else{
                        res(x.data[0]);
                    }
                }).catch(rej);
            });
        },{
            deprecated:false,
            tag:callback?.tag || ( "Data Entity "+entity.table), operationId:`${Math.random()}`,
            param:[{name:"id",type:"string",required:true}],
            query:callback?.id?.query,response:merge({200:[{
                ["application/json"]:{
                    response:{
                        name:`model-${entity.table}${callback?.id?.query?"-id":""}`,
                        subType:Object.entries(Object.assign(getDM(entity.columns),callback?.id?.out||{})).reduce((p:KeyValuePair<ComplexObject|SimpleObject|QueryParameterExt<any>| QueryParameter<any>>,c)=>{
                            if(c[1]!=="del")p[c[0]]=c[1];
                            return p;
                        },{}),
                        mode:undefined,
                        type:"object"
                    }
                }
            },""]},callback?.id?.ret)
        });
    }
    if(mode.indexOf("C")>=0){
        ctrl.addRoute<{},{},{},any>(`/${name}`,"post",(data)=>{
            return new Promise<string>((res,rej)=>{
                ((callback?.insert?.pre)?callback.insert.pre(data.body,data):Promise.resolve(data.body)).then(x=>{
                    if(x===null)return rej({code:500,message:"unable to create"});
                    entity.insert(x).then(ok=>{
                        (callback?.insert?.callback?callback.insert.callback(x,data):Promise.resolve()).then(()=>{
                            res("OK");
                        }).catch(rej);
                    }).catch(rej);
                }).catch(rej)
            })
        },{
            deprecated:false,
            tag: callback?.tag || ( "Data Entity "+entity.table) , operationId:`${Math.random()}`,
        
            body:{
                name:`model-${entity.table}${callback?.insert?.sync?"-post":""}`,
                subType:getDM(entity.columns.filter(x=>!skipCol[x.name]),callback?.insert?.sync||{}),
                
                mode:undefined,
                type:"object"
            },
            query:callback?.insert?.query,response:merge( {200:
                [
                {
                    ["application/json"]:{
                        response:{
                            name:`model-${entity.table}`,
                            subType:getDM(entity.columns),
                            mode:undefined,
                            type:"object"
                        }
                    }
                },""]
            },callback?.insert?.ret)
        })
    }
    if(mode.indexOf("U")>=0){
        ctrl.addRoute<{},{id:string},{},any>(`/${name}`,"put",(data)=>{
            return new Promise<string>((res,rej)=>{
                data.body.id = data.param.id;
                ((callback?.update?.pre)?callback.update.pre(data.body,data):Promise.resolve(data.body)).then(x=>{
                    if(x===null)return rej({code:500,message:"unable to delete"});
                        entity.update(x).then(ok=>{
                            (callback?.update?.callback?callback.update.callback(x,data):Promise.resolve()).then(()=>{
                                res("OK");
                            }).catch(rej);
                        }).catch(rej);
                }).catch(rej)
            })
        },{
            deprecated:false,
            tag:callback?.tag || ( "Data Entity "+entity.table) , operationId:`${Math.random()}`,
            param:[{name:"id",type:"string",required:true}],
            body:{
                name:`model-${entity.table}${callback?.update?.sync?"-upd":""}`,
                subType:getDM(entity.columns.filter(x=>!skipCol[x.name] && x.name!=="id"),callback?.update?.sync||{}),
                
                mode:undefined,
                type:"object"
            },
            query:callback?.update?.query,response:merge({200:[{
                ["application/json"]:{
                    response:{
                        name:`model-${entity.table}`,
                        subType:getDM(entity.columns),
                        mode:undefined,
                        type:"object"
                    }
                }
            },""]},callback?.update?.ret)
        })
    }

    if(mode.indexOf("D")>=0){
        ctrl.addRoute<{},{id:string}>(`/${name}`,"delete",(data)=>{
            return new Promise((res,rej)=>{
                (callback?.del?.pre?callback.del.pre({id:data.param.id},data):Promise.resolve({})).then(x=>{
                    if(x===null)return rej({code:500,message:"unable to delete"});
                    entity.removeByCriteria({key:"id",doc:{key:"$eq",doc:data.param.id}}).then(data=>{
                        if(data[0]){ 
                            if(callback?.del?.callback)return callback.del.callback(data[0],data).then(()=>res(data[0])).catch(rej);
                            res(data[0]);
                        }else{
                            rej({code:404,message:"data not found"})
                        }
                    }).catch(rej);
                }).catch(rej);
            })
        },{
            deprecated:false,
            tag:callback?.tag || ( "Data Entity "+entity.table) , operationId:`${Math.random()}`,
            param:[{name:"id",type:"string",required:true}],
            query:callback?.del?.query,response:merge({200:[{
                ["application/json"]:{
                    response:{
                    name:  `model-${entity.table}`,
                    subType:getDM(entity.columns),
                    mode:undefined,
                    type:"object"
                    }
                }
            },""]},callback?.del?.ret)
        });

    }

}