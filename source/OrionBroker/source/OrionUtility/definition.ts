import { _MATCHING, _MATCHING_O } from "@rmf/webappmodule/source/defiition";


export type MODEL_DEFINITION = {
    schema:string, source?:()=>Promise<DataResult<any>>, id:(data:any)=>string, type:(data:any)=>string 
} | {
    conn:string, schema:string, source:string, id:(data:any)=>string, type:(data:any)=>string, criteria: AllFilterCriteria | null
};


