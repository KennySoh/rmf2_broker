import { isElement } from "@rmf/sharedlibrary";
import { BaseFrom, Parser, Select } from "node-sql-parser";

const parser = new Parser();

function preg_quote (str : string, delimiter : string | null = null):string {
    return (str + '').replace(new RegExp('[.\\\\+*?\\[\\^\\]$(){}=!<>|:\\' + (delimiter || '') + '-]', 'g'), '\\$&');
}
function globStringToRegex(str : string) : RegExp {
    return new RegExp(preg_quote(str).replace(/\\\*/g, '.*').replace(/\\\?/g, '.'), 'g');
}


function generate(data : any) : FilterCriteria | GroupFilterCriteria {
    if(data.operator=='AND' || data.operator=='OR'){
        var left = generate(data.left), right = generate(data.right);
        return data.operator=='AND' ? {key:"$and",doc:[left, right]} : {key:"$or",doc:[left, right]};
    }
    var op : COMPARE_OPERATOR_KEY = "$eq";
    switch(data.operator){
        case ">=":op = "$gte";break;
        case "<=":op = "$lte";break;
        case ">":op = "$gt";break;
        case "<":op="$lt";break;
        case "!=":op = "$ne";break;
        case "like":op = "$like";break;
    }
    return {key: data.left.column || data.left.value, doc: op=="$like" ? globStringToRegex(data.right.value) : data.right.value};
}
export function filterCondition<T extends JSONObject>(data: T, criteria:FilterCriteria|GroupFilterCriteria):boolean{
    if(!criteria)return true;
    if(Array.isArray(criteria.doc)){
        if(criteria.key=="$and"){
            return criteria.doc.reduce((p: boolean,c)=>{
                return p && filterCondition(data,c);
            },true);
        }else{
            return criteria.doc.reduce((p: boolean,c)=>{
                return p || filterCondition(data,c);
            },false);
        }
    }else{
        var field = data[criteria.key];
        if(isElement(field)){
            switch(criteria.doc.key){
                case "$eq":return field==criteria.doc.doc;
                case "$gt":return field==null || criteria.doc.doc==null?false: field>criteria.doc.doc;
                case "$lt":return field==null || criteria.doc.doc==null?false:field<criteria.doc.doc;
                case "$gte":return field==null || criteria.doc.doc==null?false:field>=criteria.doc.doc;
                case "$lte":return field==null || criteria.doc.doc==null?false:field<=criteria.doc.doc;
                case "$ne":return field!=criteria.doc.doc;
            }
            return false;
        }else{
            return true;
        }
    }
}

export function parseStatement(statement : string):[string, QueryCriteria, null|({id:string,name:string}[])]{
    try{
        var config : Select = parser.astify(statement) as Select;
        var from : BaseFrom = (config.from||[])[0] as BaseFrom;
        
        return[ from.table, {
            criteria:config.where ? generate(config.where) : undefined,
            order: config.orderby && config.orderby[0]?{
                field:config.orderby[0].expr.column || config.orderby[0].expr.value,
                ascending:config.orderby[0].type=="ASC"
            }:undefined,
            pagination:  config.limit?{
                page_size: (config.limit.value[0]||{}).value||10,
                current_page:0
             } : undefined
        },
        config.columns[0]==="*"?null: config.columns.map(c=>({id:c.expr.column ,name: c.as||c.expr.columm}))
    ]
    }catch(ex){
        throw ex;
    }
}



export class DbTransact {

}
export abstract class DbStatement {

}

export abstract class iSequence {
    abstract process(v:any|null):string;
    get parameters() { return this._parameters; }
    protected _parameters : {name: string, value: element_type|null} [] = [];
}

export class ParamSequence extends iSequence {
    constructor(text : string = "?"){
        super();
        this.text = text;
    }
    process(v:element_type | null): string{
        this.parameters.push({name:this.text,value:v});
        return this.text;
    }
    text: string ;
}
export class NumberSequence extends ParamSequence {
    constructor(text : string = "P", count:number = 0, prefix="@"){
        super(text);
        this.prefix = prefix
        this.counter = count
    }
    process(v:element_type | null): string{
        var id = this.text+this.counter++
        this.parameters.push({name:id,value:v});
        return this.prefix+id;
    }
    private prefix:string;
    counter:number
}
export interface DatabaseConfig extends JSONObject{
    host: string
}