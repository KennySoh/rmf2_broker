import { ColumnDefinition, replaceAll , ColumnInteger, ColumnString, ColumnBoolean, ColumnFile, ColumnFloat, ColumnDate, getLog } from "@rmf/sharedlibrary"
import { DatabaseConnection } from "./DataConnection";
import { ServerConfig } from "./definition";
import { take } from "./utility";
import { ColumnComplex, ColumnComplexArray, ColumnOptions, ParameterModel } from "@rmf/sharedlibrary";
import { DbDriver, DbConnection, TableDataDB, NumberSequence } from "@rmf/drivers";
import { TableDefinition } from "@rmf/drivers/source/database/data_driver";

const logger=getLog();

const fn = (s:ParameterModel)=>(s.isPK?"A":"Z")+s.name.toLowerCase()

function getType(s:ParameterModel){
    switch(s.type){
        case "boolean": return "boolean";
        case "date": return "timestamp with time zone";
        case "integer": return "integer";
        case "number": return "float";
        case "string":{
            switch(s.SubType){
                case "email":
                case "phone":
                case "string" :return "character varying(260)"
                default: return "text";
            }
        }
        case "options": return "text[]";
        case "dropdown":return "character varying("+s.options.reduce((p,c)=>Math.max(p,c.length),128)+")";
        case "arrayModel": return "jsonb[]";
        case "complex":
        case "complexModel": return "jsonb not null"
        
        default:return "text";
    }
}


export class DatabaseDriver extends DbDriver{
    public getSchema(connection: string, schema: string, table: string): Promise<TableDefinition> {
        return new Promise((res,rej)=>{
            var key:string|null = null;
            const param=this.sequence();
            var sql=`
            SELECT cols.table_schema, cols.table_name,cols.column_name,cols.data_type,x.column_name as key,COLS.udt_name, COLS.character_maximum_length as LEN
FROM information_schema.columns as COLS
left join (select distinct a.table_catalog,a.table_schema,a.table_name,b.column_name from information_schema.table_constraints as a
left join information_schema.constraint_column_usage as b
on a.table_catalog=b.table_catalog and a.table_name=b.table_name 
where a.constraint_type in ('PRIMARY KEY','UNIQUE')) as X
on COLS.table_name=x.table_name and x.column_name=cols.column_name
and cols.table_schema=x.table_schema and cols.table_catalog=x.table_catalog
where cols.table_schema!='pg_catalog'
and cols.table_schema!='information_schema' and cols.table_name = ${param.process(table)}`;
            
            sql=sql+` and cols.table_schema = ${param.process(schema)}`;
            
            const t = DbConnection.connections[connection];
            if(!t)return rej("connection not found");
            t.connect().then(t=>{
                t.raw_search<{table_schema:string,table_name:string,column_name:string,data_type:string,udt_name:string|null,key:string|null,LEN:number|null}>(sql ,param).then(o=>{
                    const x=o?.data||[];
                    const pks:string[]=[];
                    const y2=x.map<ColumnDefinition>(y=>{
                        var tt:ColumnDefinition|null=null;
                        switch(y.data_type.toLowerCase()){
                            case "boolean":return new ColumnBoolean(y.column_name,y.key!==null);
                            case "bigint":
                            case "bit":
                            case "int":
                            case "smallint":
                            case "tinyint":return new ColumnInteger(y.column_name,y.key!==null);
                            case "numeric":
                            case "decimal":
                            case "smallmoney":
                            case "money":
                            case "float":
                            case "double":
                            case "real":return new ColumnFloat(y.column_name,y.key!==null);
                            case "date":
                            case "timestamp":
                            case "timestamptz":return new ColumnDate(y.column_name,y.key!==null);
                            case "jsonb": return new ColumnComplex(y.column_name,[]);
                            case "array": {
                                const u=y.udt_name||"".toLowerCase()
                                if(u==="jsonb")return new ColumnComplexArray(y.column_name,[]);
                                if(u.endsWith("text") || u.endsWith("char")){
                                    return new ColumnOptions(y.column_name,[],false);
                                }
                                throw new Error("postgres array subtype "+u+ " is not supported")
                            }

                            default:return new ColumnString(y.column_name,y.LEN?"string":"multiline",y.LEN===null?undefined:y.LEN,y.key!==null);
                        }
                    });
                    res({   connection, schema, table, readonly:false, column: y2   })
                }).catch(err=>{
                    logger.error(err);
                    rej("err get schema")
                });
            }).catch(rej)
            
            
        });
    }
    createSql<T extends DataSchema>(table: TableDataDB<T>): string {
        const tn = `"${table.schema}"."${table.table}"`
        const x = Object.values(table.columns.reduce((p:KeyValuePair<ParameterModel> ,c)=>{
            p[c.name] = c;
            return p;
        },{})).sort((a,b)=>{ return fn(a) > fn(b) ? 1:-1   })
        const pk = table.columns.filter(x=>x.isPK);
        const r = `CREATE TABLE ${tn}(
${
        x.map(k=>`    "${k.name}" ${getType(k)} ${k.isPK?"NOT NULL":""}`).join(",\n")
}
);
${pk.length ?
`ALTER TABLE ONLY ${tn} ADD CONSTRAINT "${replaceAll(table.schema+"_"+table.table," ","_")}_KEY" PRIMARY KEY (
 ${pk.map(x=>`"${x.name}"`).join(", ")}
);`:""}

`
        return r;
    }
    parseSql(sql: string) {
        const start = sql.toLowerCase().indexOf("create table");
        if(start<0)throw new Error("create table script not found");
        const s = take(sql);
        return s;
    }
    public getName(s: string): { schema: string | null; table: string; } {
        const ind = s.indexOf('"');
        var ind2 = s.indexOf('.');
        if(ind2>ind && ind>=0)ind2=s.indexOf(".",ind);
        const sc = s.substring(0,ind2),t = s.substring(ind2+1);
        function m(s:string){
            s=s.trim();
            if(s.startsWith('"') && s.endsWith('"')){
                return s.substring(1,s.length-2);
            }
            return s;
        }
        return {
            schema: m(sc), table: m(t)
        }
    }
    protected _config(): ColumnDefinition[] {
        return [
            new ColumnInteger("port",undefined,{required:true}),
            new ColumnString("userName","string",128,undefined,{required:true}),
            new ColumnString("password","password",undefined,undefined,{required:true}),
            new ColumnString("database","string",128, undefined,{required:true}),
        ]
    }

    constructor(){
        super(()=>new NumberSequence("",1,"$"),(s)=>`"${s}"`,(s,t)=>`"${s}"."${t}"`);
    }
    name(): string {    return "Postgres"  }


    create(name: string, config:ServerConfig): Promise<DbConnection> {
        const conn = new DatabaseConnection(name, this, config);
        return new Promise((res,rej)=>{
            res(conn);
        })
    }
    
}
