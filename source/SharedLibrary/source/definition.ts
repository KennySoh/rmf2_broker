/**
 * Primitive data type name
 */
export const SIMPLE_ELEMENT = ["date", "string", "number", "integer", "boolean"] as const



/**
 * Extended promitive data type
 */
export const SIMPLE_ELEMENT_LIST=  [...SIMPLE_ELEMENT, "email", "password", "phone","color"]as const;
/**
 * Alias of primitive Data type available in ORCA platform
 */
export const ELEMENT_TYPE_LIST= SIMPLE_ELEMENT_LIST

export const COMPARE_OPERATOR = [ ["$eq", "=", "equal to"], ["$ne", "!=", "not equal"], ["$gt", ">", "greater than"], ["$gte", ">=", "greater equal"], ["$lt", "<", "less than"], ["$lte", "<=", "less equa"],  ["$like", "like", "like"]] as const;
export const OP = [">=", "<=", "!=",  ">", "<", "=", "~"] as const;
    
export class ExtError extends Error {
    code:number
    constructor(code:number, msg:string){
        super(msg);
        this.code=code;
    }
}


export const POST_METHOD_KEY = ["get","post","delete","put"] as const
export type POST_METHOD=typeof POST_METHOD_KEY[number];


export const STATUS_STRING = ["created", "connected", "running", "closed", "error", "closing", "deleted", "unknown"] as const;
export type all_status = typeof STATUS_STRING[number];



type FIREWARE_ELEM2 = 
{
    description?:string,
    type:"boolean",
}|
{
    description?:string,
    minimum?:number,
    maximum?:number,
    type:"integer"|"number",
}|
{
    description?:string,
    enum : string[]
    format:undefined
    type:"string"
}|
{
    description?:string,
    format:"date-time"
    type:"string"
    enum:undefined
} | 
{
    enum:undefined
    description?:string,
    format:undefined
    minLength?:number,
    maxLength?:number,
    type:"string"
}  | {
    description?:string,
    properties : KeyValuePair<OPTION_DIEARE>
    type:"object"
    "x-ngsi":{type:undefined}
} | {
    description?:string,
    "x-ngsi":{type:"GeoProperty"},
    properties:{
        bbox?:{
            items:{type:"number"}
            minItems:number
            type:"array"
        },
        coordinates:{
            items:  {type: "number" }
            minItems: 2      
            type: "array"
        }
        type:{
            enum:["Point"]
        }
    }
    type:"object"
} | {
    description?:string,
    "x-ngsi":{type:"GeoProperty"},
    properties:{
        bbox?:{
            items:{type:"number"}
            minItems:number
            type:"array"
        },
        coordinates:{
            items:  {
                items : {
                    type:"number"
                }
                minItems: 2
                type: "array" 
            }
            type: "array"
        }
        type:{
            enum:["LineString"|"MultiPoint"]
        }
    }
    type:"object"
} 
| {
    description?:string,
    "x-ngsi":{type:"GeoProperty"},
    properties:{
        bbox?:{
            items:{type:"number"}
            minItems:number
            type:"array"
        },
        coordinates:{
            items:{
                items:  {
                    items : {
                        type:"number"
                    }
                    minItems: 2
                    type: "array" 
                }
                type: "array"
            }
            type:"array"
        }
        type:{
            enum:["Polygon"|"MultiLineString"]
        }
    }
    type:"object"
} | {
    description?:string,
    items : OPTION_DIEARE
    type:"array"
} 


type FIREWARE_ELEM = FIREWARE_ELEM2 & {typeName:string}

export type OPTION_DIEARE = FIREWARE_ELEM | {anyOf:FIREWARE_ELEM[], typeName:undefined, type:undefined,oneOf:undefined}| {anyOf:undefined,typeName:undefined, oneOf:FIREWARE_ELEM[], type:undefined}



export type NGSI_V2_POSITION = 
    {type: "Point", coordinates : [number,number]}|
    {type: "MultiPoint"|"LineString", coordinates : [number,number][]} |
    {type: "MultiLineString"|"Polygon", coordinates : [number,number][][]} |
    {type: "MultiPolygon", coordinates : [number,number][][][]}

export type NGSI_V2_ELEMENT = {type: "Boolean", value: boolean }|
{type: "Number", value: number} | 
{type: "Text", value: string} | 
{type : "DateTime", value: string}  | {type:"Null"}

export type NATIVE_ELEMENT_TYPE=element_type|element_type[]|NATIVE_OBJECT|NATIVE_OBJECT[];
export type NATIVE_OBJECT = KeyValuePair<NATIVE_ELEMENT_TYPE>;

export type NGSI_V2_ATTR = (NGSI_V2_ELEMENT| 
NGSI_V2_POSITION |
{type : "geo:point", value: {type: "Point", coordinates : [number,number]} } |
{type : "geo:line", value: {type: "LineString"|"MultiPoint", coordinates : [number,number][]} } |
{type:"geo:box"|"geo:polygon", value:  {type: "MultiLineString"|"Polygon", coordinates : [number,number][][]}} |
{type:"geo:json",value:NGSI_V2_POSITION}  
 | {type: "StructuredValue", value : KeyValuePair<NGSI_V2_ATTR>| NATIVE_OBJECT } |
{ type:"List", value: NATIVE_OBJECT[]|serializable[] }
)& {
    metadata? : KeyValuePair<number|string|boolean|NGSI_V2_ELEMENT>
}

export type RMF_DATA_TYPE = {id: string, type:string}


export type LD_NATIVE = string|number|boolean|{"@type":"DateTime","@value":string} | {"@type":"NULL","@value":""}

export type NGSI_LD_ATTR =( {type: "Property", value:  LD_NATIVE|KeyValuePair<NGSI_LD_ATTR>| NATIVE_OBJECT|NATIVE_OBJECT[]|LD_NATIVE[] } | 
{type:"GeoProperty",value: NGSI_V2_POSITION} |
{type:"Relationship" , value: string} ) 



export type NGSI_RAW_INTERFACE = RMF_DATA_TYPE | KeyValuePair< NATIVE_ELEMENT_TYPE>
export type NGSI_V2_INTERFACE = RMF_DATA_TYPE | KeyValuePair< NGSI_V2_ATTR>
export type NGSI_LD_INTERFACE = RMF_DATA_TYPE & KeyValuePair<NGSI_LD_ATTR>

export type NGSI_LD_ATTR_META = NGSI_LD_ATTR | KeyValuePair<string|number|boolean>
