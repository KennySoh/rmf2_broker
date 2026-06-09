import { COMPARE_OPERATOR, OP, POST_METHOD_KEY, SIMPLE_ELEMENT } from "./definition";

export function name(){ return "global"}

declare global {

    export type JSONObject = {
        [key: string]:element_type | null | JSONObject | JSONArray | undefined;
      };
      
    export  type JSONArray = Array<element_type | null | JSONObject | JSONArray>;
    
    export type GENERIC_DATA_TYPE = JSONObject | JSONArray;

    export type DataSchema =  {[key:string]:element_type|JSONObject|JSONArray|null}

    export interface FilterCriteria  {
        key: string;
        doc: {
            key: COMPARE_OPERATOR_KEY;
            doc: element_type | Date;
        };
    }
    export interface GroupFilterCriteria  {
        key: "$and" | "$or";
        doc: (FilterCriteria | GroupFilterCriteria)[];
    }
    export type serializable = number|string|boolean;
    export type element_type = serializable | Date;
    export type COMPARE_OPERATOR_KEY = typeof COMPARE_OPERATOR[number][0];
    export type data_type = typeof SIMPLE_ELEMENT[number]|"object";
    export type AllFilterCriteria = FilterCriteria | GroupFilterCriteria;
    export type integer=number

    export interface QueryCriteria {
        project?: string[];
        criteria?: AllFilterCriteria;
        order?: {
            field: string;
            ascending: boolean;
        };
        group?: string[];
        sum?: string[];
        select?: "first" | "last";
        min?: string[];
        max?: string[];
        pagination?: {
            page_size: number;
            current_page: number;
        };
    }

    export interface DataResult<T extends DataSchema> extends JSONObject{
        data: T[];
        count:number
    }
    export interface KeyValuePair<T> {
        [property :string]: T
    }

    export type OPERATOR = typeof OP[number];
    export type CRITERIA = [OPERATOR, string] | ["@@", string[]];


    export type QueryBasicParam = {q:string|string[], page?:string, size?:string, project?:string|string[], order:string|string[] };
    
    export type QueryParam ={nc?:string[]|string} & QueryBasicParam;


export type REST_INFO = string | 
{type?:"string"|"integer"|"number"|"object"|"array", enum?:element_type[], remark:string, items?:KeyValuePair<string>, ref?:[string,any]}


    
}