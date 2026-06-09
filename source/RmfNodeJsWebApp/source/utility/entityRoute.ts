import { TableDataDB, getCriteria, getValueToType, transformOp } from "@rmf/drivers";
import { response, FromObject, ProtectResponse, Protection, WebController, WebEndPoint, endPoint, param, query, OP, isGroupFilter, body, SimpleObject, ColumnString, ColumnBoolean, ColumnDefinition, ColumnMeta, getLog } from "@rmf/sharedlibrary";


import express from "express";

const logger=getLog();

function mapCriteria(q:AllFilterCriteria,entity: TableDataDB<DataSchema>, config: KeyValuePair<string>):AllFilterCriteria{
    if(isGroupFilter(q)){
        q.doc = q.doc.map(x=>mapCriteria(x, entity,config));
    }else{
        q.key = config[q.key]||q.key;
    }
    return q;
}

export function filter(QUERY:string[], entity: TableDataDB<DataSchema>, config:KeyValuePair<string>){
    const cr = QUERY.reduce((p:{[key:string]:CRITERIA[]},c)=>{
        const u = getCriteria(c);
        if(!u)return p;
        const a = p[u[0]]||[];
        a.push(u[1])
        p[u[0]] =a;
        return p;
    },{});
    const cr1= Object.entries(cr).reduce<AllFilterCriteria[]>((p:AllFilterCriteria[],c)=>{
        const t=c[1],cf = c[0];
        p.push(...t.map(x=>{
            const typ = entity.columns.filter(x=>x.display===c[0])[0];
            if(!typ)throw new Error("Column not found "+c[0])
            var val: string|string[] = x[1];
            if(x[0]==="@@" && (val ===null || Array.isArray(val))){
                const arr = val.map<FilterCriteria>(c=>({key:typ.name,doc: {key:"$eq",doc: getValueToType(typ.type, c) }}))
                return arr.length > 1? {key:"$or",doc: arr} as GroupFilterCriteria : arr[0];
            }
            if(x[0]!=="@@" && !Array.isArray(val)){
                return {key:cf, doc:{key:transformOp(x[0]),doc:getValueToType(typ.type,val) }};
            }
            throw new Error("incompatible value")
        }));
        return p;
    },[]);
    return cr1.map(x=>mapCriteria(x,entity,config) );
}


export class ConnectionRoute<U extends string, T extends ProtectResponse<U>> extends WebController<U,T> {
    
    id(): string {
        return "Table Entities"
    }
    constructor(app: express.Router, protect?:KeyValuePair<Protection<U,T>>, ){
        super(app,"/entity")
    }
    

    //#region entities
    @response("200", FromObject("",[{connect:"connection name",schema:"schema",table:"table"}]))
    @endPoint<ConnectionRoute<any,any>>("get","/entities",{tag:"Entities"})
    getEntity(meta:WebEndPoint<{},undefined,{}>){
        return Object.entries(TableDataDB.all_instances).reduce((p:{connect:string,schema?:string,table:string}[],c)=>{
            return Object.entries(c[1]).reduce((x,y)=>{
                x.push({connect:c[0],schema:y[1].schema, table:y[1].table})
                return x;
            },p)
        },[])
    }

    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @response("200", FromObject("",[{connect:"connection name",schema:"schema",table:"table",readonly:true,column:[{
        name:"column", type: "string", key: true, desc:"description"
    }]}]))
    @endPoint("get","/schema",{tag:"Entities"})
    getEntityId(meta:WebEndPoint<{},{connect:string, schema:string, table:string},{}>){
        const {connect, schema, table} = meta.param;
        const d = TableDataDB.all_instances[connect];
        if(!d)throw {code: 404,message:"entity not available"}
        const e = Object.values(d).filter(x=>x.schema===schema && x.table===table)[0];
        if(!e)throw {code: 404,message:"entity not available"}
        return {connect,schema, table, readonly: e.isView, column:e.columns.map(a=>({name:a.name, type:a.type,desc: a.description, key: a.isPK}))}
    }
    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @response("200",{mode:"",type:"object",name:"entity.schema",subType:{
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
    }})
    @endPoint("get","/definition",{tag:"Entities"})
    getSchema(meta:WebEndPoint<undefined,{connect: string, schema:string,table:string}>){
        const conn = TableDataDB.all_instances[meta.param.connect];
        const tab = Object.values(conn||{}).find(x=>x.schema===meta.param.schema && x.table===meta.param.table);
        if(!tab)throw {code:404, message:"entity not found"};
        return new Promise((res,rej)=>{
            try{
                const x:{
                    connection:string,
                    schema?:string,table:string,
                    columns: {
                        name:string, display:string, key?:boolean, description?:ColumnMeta,options?:string[]
                    }[]
                } = {
                    connection:meta.param.connect,
                    schema: tab.schema,
                    table:  tab.table,
                    columns: tab.columns.map(c=>{
                        switch(c.type){
                            case "complex":
                            case "complexModel":return {name:c.name, display:c.display||c.name, key: c.isPK, description:c.description}
                            case "file":throw c.type+ " type not supported for Database operation";
                            case "options":
                            case "dropdown":return {name:c.name, display:c.display||c.name, key: c.isPK, description:c.description, options: c.options}
                            case "string":
                            case "number":
                            case "date":
                            case "boolean":
                            case "integer":
                            case "arrayModel": return {name:c.name, display:c.display||c.name, key: c.isPK, description:c.description}
                        }
                    })
                }
                res(x)
            }catch(ex){
                rej({code:500, message:"error..."+ex})
            }
        })
    }
    //#endregion

    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @query("newColumn","strarray",{ subtype:"string", desc: `=data["field name"]`})
    @query("project","strarray",{subtype:"string",desc:"table column name"})
    @query("page",{type:"integer",minimum:0})
    @query("size",{type:"integer",minimum:0})
    @query("order","string",{desc:"field name, put (+/-) to indicate ascending or descending", subtype:"string"})
    @query("query","strarray",{ subtype:"string", desc: `({field}) ${OP.join(",")} ({value})`})
    @endPoint("get","/query",{tag:"Entities"})
    find(meta:WebEndPoint<undefined,{connect: string, schema:string,table:string},{
        query?:string[]|string, page?:number,project?:string[]|string, size?:number,order?:string,newColumn?:string
    }>){
        
        const conn = TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn||{}).find(x=>x.schema===meta.param.schema && x.table===meta.param.table);
        if(!entity)throw {code:404, message:"entity not found"};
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

        return new Promise((res,rej)=>{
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


    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @body(FromObject("",{}) as SimpleObject)
    @endPoint("post","/insert",{tag:"Entities"})
    insert(meta:WebEndPoint<undefined,{connect: string, schema:string,table:string},any>){
        const conn = TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn||{}).find(x=>x.schema===meta.param.schema && x.table===meta.param.table);
        if(!entity)throw {code:404, message:"entity not found"};
        if(entity.isView)throw {code:501, message:"insert on the entity not allowed"};
        return entity.insert(...Array.isArray(meta.body)?meta.body:[meta.body])
    }


    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @body(FromObject("",{}) as SimpleObject)
    @query("insert","boolean",{desc:"insert if not exist"})
    @endPoint("post","/update",{tag:"Entities"})
    update(meta:WebEndPoint<undefined,{connect: string, schema:string,table:string},{insert?:boolean},any>){
        const conn = TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn||{}).find(x=>x.schema===meta.param.schema && x.table===meta.param.table);
        if(!entity)throw {code:404, message:"entity not found"};
        if(entity.isView)throw {code:501, message:"insert on the entity not allowed"};
        return (meta.query.insert? entity.updateAppend(meta.body) :entity.update(meta.body));
    }
    
    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @query("flush","boolean")
    @query("key","strarray",{subtype:"string"})
    @endPoint("delete","/deletekey",{tag:"Entities"})
    deleteByKey(meta:WebEndPoint<undefined,{connect: string, schema:string,table:string},{key?:string[],flush?:boolean}>){
        const conn = TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn||{}).find(x=>x.schema===meta.param.schema && x.table===meta.param.table);
        if(!entity)throw {code:404, message:"entity not found"};
        if(entity.isView)throw {code:501, message:"insert on the entity not allowed"};
        const keys = entity.columns.filter(x=>x.isPK);
        const len = (meta.query.key||[]).length;
        if(len!==keys.length && !meta.query.flush)throw {code:500,message: `expected key is expected [${keys.map(x=>x.name).join(", ")}]`};
        if(meta.query.flush && len)throw {code:500,message: `flush and key cannot be toogether`};
        return entity.remove(...meta.query.key||[]);
    }

    @param("table","string",{required:true})
    @param("schema","string",{required:true})
    @param("connect","string",{required:true})
    @query("query","strarray",{ subtype:"string", desc: `({field}) ${OP.join(",")} ({value})`})
    @endPoint("delete","/deleteCriteria",{tag:"Entities"})
    deleteCriteria(meta:WebEndPoint<undefined,{connect: string, schema:string,table:string},{query?:string[]|string}>){
        const conn = TableDataDB.all_instances[meta.param.connect];
        const entity = Object.values(conn||{}).find(x=>x.schema===meta.param.schema && x.table===meta.param.table);
        if(!entity)throw {code:404, message:"entity not found"};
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