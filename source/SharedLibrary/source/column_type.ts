import { replaceAll } from "./utility";

export type ColumnDefinition = ColumnComplexArray| ColumnFile | ColumnBoolean | ColumnComplex | ColumnDropdown | ColumnFloat | ColumnInteger | ColumnOptions | ColumnDate | ColumnString;
export type STRING_TYPE =  "email" | "phone" | "password" | "multiline" | "string";
export type ParameterModel = ColumnDefinition | ParamModel | ComplexModel;

export interface ColumnMeta extends JSONObject {
    description:string|null,
    meta:string|null,
    required:boolean|null
}

export abstract class ColumnBase { 
    protected constructor(name: string,pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){ 
        this._name=name; this._pk = !!pk;this.description= Object.assign({description:null, meta:null, required:false},desc||{}) as ColumnMeta;
        if(alias===undefined){
            alias = replaceAll(replaceAll(name,"_"," "),"-"," ").split(" ").filter(x=>x.length).map((x,i)=>{
                if(i===0)return x;
                return x.substring(0,1).toUpperCase()+x.substring(1).toLowerCase();
            }).join("");
            alias = alias.replace(/[^a-zA-Z0-9]+/g, '');
        }
        this._alias = alias;
    }
    protected copy(c:ColumnBase){
        this._name=c.name;
        this._pk = c.isPK;
        this._alias = c._alias;
        this.description = c.description;
    }

    overwriteAlias(s:string){
        this._alias=s;
    }
    abstract clone():ColumnBase;


    abstract get type(): data_type|"dropdown"|"options"|"complex" |"file"|"arrayModel"
    
    private _name: string
    private _pk:boolean
    private _alias?:string|null;
    description:ColumnMeta
    get display(){ return this._alias || this._name; }
    get alias(){return this._alias;}
    get name (){ return this._name; }
    get isPK() {return this._pk}
    set PK(v:boolean){ this._pk = v;}
    get isRequried() { return !!this.description.required || this._pk};

    changeName(s:string){
        this._name = s;
    }
}

export class ColumnInteger extends ColumnBase {
    constructor(name: string,pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){
        super(name,pk,desc,alias);
    }
    clone(): ColumnInteger {
        return new ColumnInteger(this.name, this.isPK, this.description, this.alias);
    }

    get type() { return "integer" as const}
}
export class ColumnBoolean extends ColumnBase {
    constructor(name: string,pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){
        super(name,pk,desc,alias);
    }
    clone(): ColumnBoolean {
        return new ColumnBoolean(this.name, this.isPK, this.description, this.alias);
    }
    get type() { return "boolean" as const}
}
export class ColumnDate extends ColumnBase {
    constructor(name: string,pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){
        super(name,pk,desc,alias);
    }
    clone(): ColumnDate {
        return new ColumnDate(this.name, this.isPK, this.description, this.alias);
    }
    
    get type() { return "date" as const}
}
export class ColumnFloat extends ColumnBase{
    constructor(name: string,pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){
        super(name,pk,desc,alias);
    }
    clone(): ColumnFloat {
        const e = new ColumnFloat(this.name, this.isPK, this.description, this.alias);
        e.precision = this.precision;
        return e;
    }
    
    get type() { return "number" as const}
    precision?:number
}



export class ColumnString extends ColumnBase{
    constructor(name: string, subType?:STRING_TYPE, maxLength?:number,pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){
        super(name,pk,desc,alias);
        this._subType=subType||"string";
        this._maxLength = maxLength;
    }
    get MaxLength() { return this._maxLength;}
    get SubType(){return this._subType;}
    get type() { return "string" as const }
    private _maxLength?:number
    private _subType:STRING_TYPE
    clone(): ColumnString {
        const e = new ColumnString(this.name, this._subType, this.MaxLength, this.isPK, this.description, this.alias);
        return e;
    }
}
export class ColumnFile extends ColumnBase{
    constructor(name: string, desc?:Partial<ColumnMeta>, alias?:string|null){
        super(name,false,desc,alias);
    }
    get type() { return "file" as const }
    clone(): ColumnFile {
        const e = new ColumnFile(this.name,  this.description, this.alias);
        return e;
    }
}
export class ColumnDropdown extends ColumnBase{
    constructor(name:string, options: string[],pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){ 
        super(name,pk,desc,alias); 
        this._options = options;
    }
    get type() { return "dropdown" as const }
    get options() { return this._options;}
    private _options: string[] ;
    clone(): ColumnDropdown {
        const e = new ColumnDropdown(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
export class ColumnOptions extends ColumnBase{
    constructor(name: string, options: string[],pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){ 
        super(name,pk, desc,alias); 
        this._options = options;
    }
    get type() { return "options" as const }
    get options() { return this._options;}
    private _options: string[] ;
    
    clone(): ColumnOptions {
        const e = new ColumnOptions(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
export class ColumnComplex extends ColumnBase{
    constructor(name: string, options: ColumnDefinition[],pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){ 
        super(name,pk,desc,alias); 
        this._options = options;
    }
    get type() { return "complex" as const }
    get options() { return this._options; }
    private _options: ColumnDefinition[] ;
    clone(): ColumnComplex {
        const e = new ColumnComplex(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
export class ColumnComplexArray extends ColumnBase{
    constructor(name: string, options: ColumnDefinition[],pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){ 
        super(name,pk,desc,alias); 
        this._options = options;
    }
    get type() { return "arrayModel" as const }
    get options() { return this._options; }
    private _options: ColumnDefinition[] ;
    clone(): ColumnComplexArray {
        const e = new ColumnComplexArray(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
export class ParamModel {
    constructor(name: string, pk?:boolean, desc?:Partial<ColumnMeta>, alias?:string|null){ 
        this._name=name; this._pk = pk===true; this.description =  Object.assign({description:null, meta:null, required:false},desc||{}) as ColumnMeta;
        this._alias = alias;
    }
    get type() { return "arrayModel" as const}
    get display(){ return this._alias||this._name; }
    private _alias:string|undefined|null
    private _name: string
    private _pk:boolean
    description:ColumnMeta
    get name (){ return this._name; }
    get isPK() {return this._pk}
    set PK(v:boolean){ this._pk = v;}    
    get alias() { return this._alias;}

    clone(): ParamModel {
        const e = new ParamModel(this.name,  this.isPK, this.description, this.alias);
        return e;
    }
    overwriteAlias(s:string){
        this._alias=s;
    }
    
}
export class ComplexModel {
    constructor(name: string, child: {name?:string, child: (ParameterModel|ComplexArray)[] },  desc?:Partial<ColumnMeta>, alias?:string|null){ 
        this._name=name; this.description =  Object.assign({description:null, meta:null, required:false},desc||{}) as ColumnMeta;
        this.child = child;
        this._alias= alias;
    }
    get display(){ return this._alias||this._name; }
    private _alias:string|undefined|null;
    
    child: {name?:string, child:  (ParameterModel|ComplexArray)[] }
    get type() { return "complexModel" as const}
    private _name: string
    get isPK() {return false; }
    description:ColumnMeta
    get name (){ return this._name; }
    get alias(){ return this._alias;}
    get isRequried() { return !!this.description.required }
    clone(): ComplexModel {
        const e = new ComplexModel(this.name,  this.child,this.description, this.alias);
        return e;
    }
    overwriteAlias(s:string){
        this._alias=s;
    }
    
}
export class ComplexArray {
    constructor(name: string, child: {name?:string, child: ParameterModel[] },  desc?:Partial<ColumnMeta>, alias?:string|null){ 
        this._name=name; this.description =  Object.assign({description:null, meta:null, required:false},desc||{}) as ColumnMeta;
        this.child = child;
        this._alias = alias;
    }
    get display(){ return this._alias||this._name; }
    private _alias:string|undefined | null
    
    child: {name?:string, child: ParameterModel[] }
    get type() { return "complexArray" as const}
    private _name: string
    get isPK() {return false; }
    description:ColumnMeta
    get name (){ return this._name; }
    get alias(){ return this._alias;}

    clone(): ComplexArray {
        const e = new ComplexArray(this.name,  this.child,this.description, this.alias);
        return e;
    }
    overwriteAlias(s:string){
        this._alias=s;
    }
    

}

