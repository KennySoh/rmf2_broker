
import { SystemDataTable, GetDataById } from "@rmf/drivers";
import { AuditDataSchema } from "@rmf/drivers/source/database/data_table";
import { Broadcast, ColumnString, ColumnComplex, ColumnOptions, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import { _MATCHING } from "@rmf/webappmodule/source/defiition";
import { getSink } from ".";

const driver = SYSTEM_CONSTANT.SYSTEM_DB_NAME


const schema = SYSTEM_CONSTANT.DB_SCHEMA;


export interface iOrionYamlModel extends DataSchema {
    id:string,
    description:string,
    filename:string,
    fileData:string|null,
}


export class YamlModel extends SystemDataTable<iOrionYamlModel> {
    static instance: YamlModel;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"OrionYamlModel",schema,false,false,[
            new ColumnString("id", "string", 128,true),
            new ColumnString("description", "multiline", undefined,false),
            new ColumnString("filename", "string", 260,false),
            new ColumnString("fileData", "multiline", undefined,false)
        ])
        YamlModel.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string>,system?:boolean): Promise<DataResult<iOrionYamlModel & AuditDataSchema>> {
        if(system){
            return GetDataById<iOrionYamlModel & AuditDataSchema>(query,"models",this,(id,data)=>{
                return {
                    id, description:"", filename: id, fileData: data, CreatedBy:"-", UpdatedBy:"-", CreationTime:new Date(), UpdateTime:new Date()
                }
            },newColumn);
        }
        return super.read(query,newColumn);
    }
}
export interface iOrionDataModel extends DataSchema {
    id:string,
    description:string,
    modelName:string,
    data:any,
    context:string[]
}

export interface iEventModel extends DataSchema {
    id:string, description:string, data:any
}
export class EventDataModel extends SystemDataTable<iEventModel> {
    static instance: EventDataModel;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"EventDataModel",schema,false,false,[
            new ColumnString("id", "string", 128,true),
            new ColumnString("description", "multiline", undefined,false),
            new ColumnComplex("data",[])
        ])
        EventDataModel.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string>,system?:boolean): Promise<DataResult<iEventModel & AuditDataSchema>> {
        
        return super.read(query,newColumn);
    }
}

export class OrionDataModel extends SystemDataTable<iOrionDataModel> {
    static instance: OrionDataModel;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"OrionDataModel",schema,false,false,[
            new ColumnString("id", "string", 128,true),
            new ColumnString("description", "multiline", undefined,false),
            new ColumnString("modelName","string",260),
            new ColumnComplex("data",[]),
            new ColumnOptions("context",[])
        ])
        OrionDataModel.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string>,system?:boolean): Promise<DataResult<iOrionDataModel & AuditDataSchema>> {
        if(system){
            return GetDataById<iOrionDataModel & AuditDataSchema>(query,"mapping",this,(id,data)=>{
                let curKey:string|null=null;
                const o = data.split("\n").map(e=>e.trim()).reduce((p:KeyValuePair<string[]>,c)=>{
                    if(c.startsWith("#") && c.endsWith(":")){
                        curKey = c.substring(1,c.length-1).trim().toUpperCase();
                        return p;
                    }
                    if(curKey===null)return p;
                    p[curKey]=p[curKey]||[];
                    p[curKey].push(c);
                    return p;
                },{})
                
                return {
                    id, description:"",  context:o["CONTEXT"],servicePath:o["SERVICE"][0],
                    data: JSON.parse(o["DATA"].join("\n")),modelName:id,source: o["SOURCE"][0],
                    CreatedBy:"", UpdatedBy:"",CreationTime:new Date(), UpdateTime:new Date()
                }
                
            },newColumn);
        }
        return super.read(query,newColumn);
    }
}
export type iActualOrionDataModel =  {
    id:string,
    description:string,
    data:KeyValuePair<_MATCHING>
};
export interface iTypePipeline extends DataSchema {
    id:string,
    sink:string[]
    context:string[]|null
}
export class TypePipeline extends SystemDataTable<iTypePipeline> {
    static instance: TypePipeline;
    constructor(broadcast:Broadcast){
        super(broadcast,`${driver}`,"DataTypePipeline",schema,false,false,[
            new ColumnString("id", "string", 128,true,{description:"object type in NGSI-data model",meta:null}),
            new ColumnOptions("sink",Object.keys(getSink())),
            new ColumnOptions("context",[])
        ])
        TypePipeline.instance = this;
    }
    read(query: QueryCriteria, newColumn?: KeyValuePair<string>,system?:boolean): Promise<DataResult<iTypePipeline & AuditDataSchema>> {
        if(system){
            return GetDataById<iTypePipeline & AuditDataSchema>(query,"types",this,(id,data)=>{
                let curKey:string|null=null;
                const o = data.split("\n").map(e=>e.trim()).reduce((p:KeyValuePair<string[]>,c)=>{
                    if(c.startsWith("#") && c.endsWith(":")){
                        curKey = c.substring(1,c.length-1).trim().toUpperCase();
                        return p;
                    }
                    if(curKey===null)return p;
                    p[curKey]=p[curKey]||[];
                    p[curKey].push(c);
                    return p;
                },{})
                const SINK:{sink:string[], context:string[]} = JSON.parse(data);
                return {
                    id, description:"", 
                    sink:SINK.sink,context:SINK.context,
                    CreatedBy:"", UpdatedBy:"",CreationTime:new Date(), UpdateTime:new Date()
                }
            },newColumn);
        }
        return super.read(query,newColumn);
    }
}

class Entities {
    static instance:Entities;
    YamlRepository:  YamlModel;
    OrionDataModel:  OrionDataModel;
    TypePipeline: TypePipeline;
    EventModel:EventDataModel;
    constructor(broadcast:Broadcast){
        this.EventModel = new EventDataModel(broadcast);
        this.YamlRepository = new YamlModel(broadcast);
        this.OrionDataModel = new OrionDataModel(broadcast);
        this.TypePipeline = new TypePipeline(broadcast);
    }
}
export function initiate(broadcast:Broadcast){
    Entities.instance = new Entities(broadcast);
}

export function getModel() { return Entities.instance; }

