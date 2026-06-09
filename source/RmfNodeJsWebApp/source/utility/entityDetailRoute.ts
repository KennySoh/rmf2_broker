import { FromObject, ProtectResponse, Protection, WebController, WebEndPoint, OP, SimpleObject, ColumnMeta, AllObject, SWAGGER_ELEM, QueryParameterExt, ParameterModel, replaceAll, QueryParameter, getLog } from "@rmf/sharedlibrary";
import express from "express";
import { filter } from "./entityRoute";
import { TableDataDB } from "@rmf/drivers";


const logger=getLog();
function f(s:string){
    return replaceAll(s,"@","")
}

export class TableRoute<TT extends DataSchema, U extends string, T extends ProtectResponse<U>> extends WebController<U,T> {
    
    id(): string {
        return "Table Entity"
    }
    get name(){
        
        const {driver,schema,table}=this.table;
        return `${f(driver)}/${f(schema||"schema")}/${f(table)}`;
    }
    protected table:TableDataDB<TT>

    constructor(app: express.Router, table:TableDataDB<TT>, protect?:KeyValuePair<Protection<U,T>>, baseUrl?:string ){
        super(app,baseUrl || `/table/${f(table.driver)}/${f(table.schema||"schema")}/${f(table.table)}`,protect)
        this.table=table;

        const yt= table;

        function produce(col:ParameterModel[]){
            return col.reduce((x:KeyValuePair<SimpleObject|QueryParameterExt<any>>,y)=>{
                switch(y.type){
                    case "integer":
                    case "string":
                    case "number":
                    case "boolean": x[y.name] = { mode:"" , name:'', type: y.type, required: y.PK };break;
                    case "date":x[y.name] = { mode:"" , name:'', type:{type:"string",format:"date-time"},subType:undefined, required: y.PK };break;
                    case "dropdown":x[y.name] = { mode:"" , name:'', type:{type:"string",enum: y.options} , required: y.PK};break;
                    case "complex": x[y.name] = {mode:"", name:"",type:"object",subType:produce(y.options), required: y.PK};break;
                    case "options": x[y.name] = {mode:"", name:"", type:"strarray", subType:undefined, required:y.PK};break;
                    case "complexModel":x[y.name] = {mode:"", name:"", type:"array", subType:produce((y.child.child||[]) as any[]), required:false};break;
                }
                return x;
            },{})
        }

        const ObjectModel:SimpleObject = {
            mode:"", name:this.name, type:"object", subType: produce(yt.columns)
        }
        const a:AllObject<SWAGGER_ELEM>|null=null;
        let ind = 0;
        const tag=`Entity (${this.name})`, operationId=`${new Date().getTime()}-${Math.random()}`;
        this.addRoute("/schema","get",this.getEntityId.bind(this),{
            tag,operationId:operationId+`${++ind}`,deprecated:false,
            response:{
                "200":[
                    {["application/json"]:{
                        description:"", response:FromObject("",[{connect:"connection name",schema:"schema",table:"table",readonly:true,column:[{
                        name:"column", type: "string", key: true, desc:"description"
                        }]}])
                    }},""
                ]
            }
        });
        this.addRoute("/definition","get",this.getSchema.bind(this),{
            tag,operationId:operationId+`${++ind}`,deprecated:false,
            response:{
                "200":
                [
                    {["application/json"]:{
                        description:undefined, response:{mode:"",type:"object",name:"entity.schema",subType:{
                            connection: { mode:"", type:"string",name:""},
                            schema: { mode:"", type:"string",name:""},
                            table: { mode:"", type:"string",name:""},
                            columns:{
                                mode:"",type:"array",name:"", subType:{
                                    name: { mode:"", type:"string",name:""},
                                    display: { mode:"", type:"string",name:""},
                                    key: { mode:"", type:"boolean",name:""},
                                    description: { mode:"", type:"object",name:"", subType:{}},
                                    options: { name:"", mode:"", type:"array",subType:undefined}
                                }
                            }
                        }}
                    }
                },""]
            }
        })
        this.addRoute<{},{},{
            query?:string[]|string, page?:number,project?:string[]|string, size?:number,order?:string,newColumn?:string
        }>("/query","get",this.find.bind(this),{
            tag,operationId:operationId+`${++ind}`,deprecated:false,
            response:{
                "200":[
                    {["application/json"]:{
                    description:undefined,response:{
                        mode:"", name:"", type:"object",subType:{count:{mode:"",name:"",type:"integer"}, data:
                        {mode:"",name:"", type:"array",subType:ObjectModel.subType} 
                        }
                    }}
                    },""
                ]
            },
            query:[
                {name:"newColumn", mode:"",type:"strarray",subType:"string", description:`functional calls <=data["field name"]>, field:(${yt.columns.map(k=>k.name).join(", ")})`},
                {name:"project", mode:"",type:"strarray",subType:"string", enum:yt.columns.map(k=>k.name), description:`columns to be displayed`},
                {name:"page",type:{type:"integer",minimum:0}},
                {name:"size",type:{type:"integer",minimum:0},description:"number of line per page"},
                {name:"order",type:{type:"string",enum:yt.columns.map(x=>`+${x.name}`).concat(...yt.columns.map(x=>`-${x.name}`))}},
                {name:"query", mode:"",type:"strarray",subType:"string", description: `({field}) ${OP.join(",")} ({value})`},
            ]
        })
        const msg:SimpleObject = {
            type:"object",name:"",mode:undefined,subType:{
                "code":{type:"number",name:""},
                "message":{type:"string",name:""}
            }
        }
        this.addRoute<{},{},any>("/insert","post",this.insert.bind(this),{
            deprecated:false,
            tag,operationId:operationId+`${++ind}`,response:{
                "200":[{["application/json"]: { response:msg}},""],
                "404":[{["application/json"]: { response:msg}},""],
                "500":[{["application/json"]: { response:msg}},""],
            },body:ObjectModel
        })
        this.addRoute<{},any,{insert?:boolean}>("/update","post",this.update.bind(this),
        {
            deprecated:false,
            tag,operationId:operationId+`${++ind}`,
            body:ObjectModel,
            query:[{name:"insert", type:"boolean", description:"Append if does not exist"}],
            response:{
                "200":[
                    {["application/json"]:
                        {description:undefined, response:{mode:"", type:"array",name:"", subType:ObjectModel.subType}}
                    },""
                ]
            }
        })
        const keys = this.table.columns.filter(x=>x.isPK && x.type!=="arrayModel" && x.type!=="complex" && x.type!=="complexModel") ;
        this.addRoute<{},{}, {flush?:boolean}>("/deleteKey","delete",this.deleteByKey.bind(this),{
            tag,operationId:operationId+`${++ind}`,deprecated:false,
            response:{"200":[
                {["application/json"]:
                {response:{mode:"", type:"string",name:""}}},""
            ]},
            param:keys.map(x=>{
                return {mode:"", name:x.name, type: x.type, required:true} as QueryParameter<any>
            })
        });

        this.addRoute<{},{},{query?:string[]|string}>("/delete","delete",this.deleteCriteria.bind(this),{
            tag,operationId:operationId+`${++ind}`,deprecated:false,
            response:{"200":[
                    {["application/json"]:
                    {response:{mode:"", type:"string",name:""}}},""
            ]},
            query:[
                {name:"query", mode:"",type:"strarray",subType:"string", description: `({field}) ${OP.join(",")} ({value})`}
            ]
        });
    }

    
    getEntityId(meta:WebEndPoint<{},{},{}>){
        const e=this.table;
        const connect = e.driver;
        const schema  = e.schema;
        const table   = e.table;
        if(!e)throw {code: 404,message:"entity not available"}
        return Promise.resolve({connect,schema:schema||null, table, readonly: e.isView, column:e.columns.map(a=>({name:a.name, type:a.type,desc: a.description, key: a.isPK}))});
    }
    getSchema(meta:WebEndPoint<{},{},{}>){
        const tab=this.table;
        return new Promise<JSONObject>((res,rej)=>{
            try{
                const x:{
                    connection:string,
                    schema:string|null,table:string,
                    columns: {
                        name:string, display:string, key?:boolean, description:ColumnMeta|null,options:string[]|null,type:string
                    }[]
                } = {
                    connection:tab.driver,
                    schema: tab.schema||null,
                    table:  tab.table,
                    columns: tab.columns.map(c=>{
                        switch(c.type){
                            case "complex":
                            case "complexModel":
                            case "file":throw c.type+ " type not supported for Database operation";
                            case "options":
                            case "dropdown":return {name:c.name,type:c.type, display:c.display||c.name, key: c.isPK, description:c.description||null, options: c.options||null}
                            case "string":
                            case "number":
                            case "date":
                            case "boolean":
                            case "integer":
                            case "arrayModel": return {name:c.name,type:c.type, display:c.display||c.name, key: c.isPK, description:c.description||null, options:null}
                        }
                    })
                }
                res(x)
            }catch(ex){
                rej({code:500, message:"error..."+ex})
            }
        })
    }
    find(meta:WebEndPoint<{},{},{
        query?:string[]|string, page?:number,project?:string[]|string, size?:number,order?:string,newColumn?:string
    }>){
        
        const entity = this.table;
        const cfg=entity.columns.reduce((p:KeyValuePair<string>,c)=>{
            p[c.display]=c.name;
            return p;
        },{});
        
        const {query , page, size, project, order, newColumn} = meta.query||{};
        const QUERY = (typeof query==="string" ? query.split("|"):query)||[];
        
        const PROJECT = (typeof project==="string" ? project.split("|"):project)||[]
        let ORDER : [string,boolean]|null=null;
        if(order){
            const a = order.substring(0,1);
            const o = (a==="-" || a==="+") ?  order.substring(1) : order;
            ORDER = [o, a==="+"];
        };
        const cr1 = filter(QUERY,entity,cfg);
        
        const pg = size && size>0 ? {
                page_size: size,
                current_page: page||0
        }:undefined;
        const NC = newColumn ? (Array.isArray(newColumn)?newColumn:[newColumn]) : undefined
        const ccr: QueryCriteria = { project: PROJECT.length?PROJECT:undefined, pagination: pg,  order: ORDER?{field: ORDER[0], ascending: ORDER[1]}:undefined  , criteria: cr1.length ? {key:"$and",doc: cr1} : cr1[0]};

        return new Promise<JSONObject>((res,rej)=>{
            entity.read(ccr, NC?.reduce((p:KeyValuePair<string>,c)=>{
                const ind = c.indexOf("=");
                if(ind>0){
                    p[c.substring(0,ind)]=c.substring(ind+1).trim();
                }
                return p;
            })).then(x=>{
                res(x);
            }).catch(ex=>{
                logger.error(ex);
                rej({code:500,message:ex});
            });
        })

    }
    insert(meta:WebEndPoint<{},{},any>){
        const entity = this.table;
        if(!entity)throw {code:404, message:"entity not found"};
        if(entity.isView)throw {code:500, message:"insert on the ["+this.name+"] not allowed"};
        return new Promise<{code:number,message:string}>((res,rej)=>{
            entity.insert(...Array.isArray(meta.body)?meta.body:[meta.body]).then(a=>{
                res({code:200,message:"success"});
            }).catch(ex=>{
                rej("error");
            });
        });
    }
    update(meta:WebEndPoint<{},{},{insert?:boolean},any>){
        const entity = this.table;
        if(entity.isView)throw {code:501, message:"insert on the entity not allowed"};
        return Promise.resolve(meta.query?.insert? entity.updateAppend(meta.body) :entity.update(meta.body));
    }
    
    deleteByKey(meta:WebEndPoint<{},any,{flush?:boolean}>){
        const entity = this.table
        if(entity.isView)throw {code:501, message:"insert on the entity not allowed"};
        const keys = entity.columns.filter(x=>x.isPK);
        const yr = keys.map<FilterCriteria>(x=>{
            return {key:x.name,doc:{key:"$eq",doc:meta.param[x.name]}};
        })
        const cr1:AllFilterCriteria = yr.length===1?yr[0]:{key:"$and",doc:yr}
        return entity.removeByCriteria(cr1);
    }

    
    deleteCriteria(meta:WebEndPoint<{},{},{query?:string[]|string}>){
        const entity = this.table
        if(entity.isView)throw {code:501, message:"insert on the entity not allowed"};
        const {query } = meta.query||{};
        const QUERY = (typeof query==="string" ? query.split("|"):query)||[];
        const cfg=entity.columns.reduce((p:KeyValuePair<string>,c)=>{
            p[c.display]=c.name;
            return p;
        },{});
        const cr1 = filter(QUERY,entity,cfg);
        const cr:AllFilterCriteria = cr1.length ? {key:"$and",doc: cr1} : cr1[0]
        return entity.removeByCriteria(cr);
    }
    
}