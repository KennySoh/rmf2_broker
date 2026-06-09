import { COMPARE_OPERATOR, ColumnDefinition, SIMPLE_ELEMENT, getLog, isGroupFilter } from "@rmf/sharedlibrary"
import { DbDriver } from "./data_driver";
import { TableDataDB } from "./data_table";
import {randomUUID} from "crypto"
import { DatabaseConfig, DbTransact, iSequence } from "./utility";

const logger=getLog();

function cb(s:string){
    return `"${s}"`;
}

function get_filter(c:FilterCriteria|GroupFilterCriteria, _seq:iSequence, column?:(s:string)=>string):{filter:string, seq:iSequence}{
    const _c = column||cb
    if(isGroupFilter(c)){
        var te = c.doc;
        var o = te.map(v=>{
            return get_filter(v,_seq,column);
        })
        return {
            filter: o.map(x=>x.filter).join(` ${c.key==="$and"?"and":"or"} `),
            seq:_seq
        }
    }else{
        var x = COMPARE_OPERATOR.filter(op=>op[0]==c?.doc?.key);
        if(c.doc.doc===null){
            return {
                filter:`${_c(c.key)} is null`, seq: _seq
            };
        }
        return {
            filter:`(${_c(c.key)} ${x[0][1]} ${_seq.process(c.doc.doc)})`,
            seq: _seq
        }
    }
}

export function generateStatement(criteria: QueryCriteria,seq:iSequence, column?:(s:string)=>string):{order?:string, filter?:string, sequence:iSequence}{
    var filter = criteria.criteria?.key?get_filter(criteria.criteria,seq):undefined;
    var ordder = criteria.order?` order by "${criteria.order.field}" ${criteria.order.ascending?"asc":"desc"}`:undefined
    return { filter:filter?.filter, order:ordder, sequence:seq};
}

export abstract class DbConnection {
    static SYSTEM_CONNECT:DbConnection|null=null;
    static __flag :KeyValuePair<string> ={};
    static connections : {[key:string]: DbConnection} = {};
    private _name:string
    protected _config:DatabaseConfig;
    driver: DbDriver;
    private __tag : string|null = null;
    get SessionID(){return this.__tag;}
    protected callback(s:string){ return this.driver.callback(s); }
    protected sequence(){return this.driver.sequence()}
    protected tableName(schema:string,name:string){
        return this.driver.table(schema,name);
    }
    abstract get type():string
    get Config(){return this._config;}
    constructor(name:string, driver:DbDriver,config:DatabaseConfig, noRegister?:boolean){
        if(name?.length && DbConnection.connections[name] && !noRegister)throw new Error("Database connection already exist !");
        this._config=config;
        this._name = name;
        this.driver = driver;
        if(name.length && !noRegister)DbConnection.connections[name] = this;
    }
    abstract clone():DbConnection;
    get name() { return this._name; }
    abstract read<T extends DataSchema>(entity : TableDataDB<T>,  criteria:QueryCriteria ):Promise<DataResult<T>>;
    abstract raw_search<S extends DataSchema>(statement: string,seq : iSequence):Promise<{data:S[],column:
        ({name:string,type:data_type|"object",len?:number}|
        {name:string,type:"array",subtype:string,len?:number})[]
    }|null>;
    
    insert<T extends DataSchema>(entity : TableDataDB<T>, ...data:T[]):Promise<boolean>{ return Promise.resolve(false); }
    updateByCriteria<T extends DataSchema>(entity : TableDataDB<T>, data: Partial<T>, criteria:AllFilterCriteria):Promise<T[]|null> { return Promise.resolve(null); }
    removeByCriteria<T extends DataSchema>(entity : TableDataDB<T>, criteria:AllFilterCriteria):Promise<T[]|null> { return Promise.resolve(null); }
    abstract dispose():Promise<void>
   
    transact(): Promise<DbTransact> {
        throw new Error("Method not implemented.");
    }
    commit(trans: DbTransact): Promise<boolean> {
        throw new Error("Method not implemented.");
    }
    rollback(trans: DbTransact): Promise<boolean> {
        throw new Error("Method not implemented.");
    }
    connect(label?:string):Promise<DbConnection>{
        
        const y= this.clone();
        const yy  = (label||randomUUID())+"-"+new Date().getTime()
        y.__tag=yy;
        return new Promise((res,rej)=>{
            y._connect().then(ok=>{
                DbConnection.__flag[yy]
                if(ok){
                    return res(y);
                }
                y.close().finally(()=>{
                    rej("error");
                })
            }).catch(ex=>{
                logger.error(ex);
                rej(ex);
            })
        });
    }
    abstract _connect(): Promise<boolean>;
    abstract _close(): Promise<void>;
    close(label?:string){
        delete DbConnection.__flag[this.__tag||""];
        this.__tag=this.__tag+"_closed";
        return this._close();
    }
    update<T extends DataSchema>(entity: TableDataDB<T>, data: Partial<T>, ...id:element_type[]){
        const cr = entity.columns.filter(x=>x.isPK).map<FilterCriteria>((c,i):FilterCriteria=>{
            return {key:c.name,doc:{ key:"$eq",doc:id[i]}};
        })
        const a: AllFilterCriteria = cr.length<2?cr[0]:{key:"$and",doc: cr};
        return this.updateByCriteria(entity,data, a);
    }
    remove<T extends DataSchema>(entity: TableDataDB<T>,...id:element_type[]){
        const cr = entity.columns.filter(x=>x.isPK).map<FilterCriteria>((c,i):FilterCriteria=>{
            return {key:c.name,doc:{key:"$eq",doc:id[i]}};
        })
        const a: AllFilterCriteria = cr.length<2?cr[0]:{key:"$and",doc: cr};
        return this.removeByCriteria(entity, a);
    }
    count(table: string, _criteria?: QueryCriteria | undefined): Promise<number> {
        const criteria=_criteria||{};
        var stmt = `from ${table}`;
        var cr = generateStatement(criteria, this.sequence(), this.callback);
        if(cr.filter){
            stmt = stmt+" where "+cr.filter;
        }
        return new Promise((R,J)=>{
            this.raw_search("select count(*)"+stmt,cr.sequence).then(ycount1=>{
                const ycount = ycount1?.data;
                if(!ycount)return J("ERROR QUERY COUNT");
                const count = ycount.length===0?[{cnt:0}]:ycount;
                R(((Object.values(count[0])||[])[0]) as number||0)
            });
        });
    }
    find_by_id<T extends DataSchema>(columns: ColumnDefinition[],keys: element_type[]):FilterCriteria | GroupFilterCriteria{
        const k = columns.filter(k=>k.PK);
        if(k.length!=keys.length || k.length==0)throw "invalid keys criteria";
        if(k.length==1){
            return { key: k[0].name, doc: {key:"$eq", doc:keys[0]} }
        }
        return {key:"$and", doc:k.map((c,i)=>{return { key: c.name, doc: {key:"$eq", doc: keys[i]} }})}
    }
}

