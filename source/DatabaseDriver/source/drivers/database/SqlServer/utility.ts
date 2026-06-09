import { TediousType, TYPES, Request } from "tedious"
import { ColumnDefinition, ColumnString, ColumnFloat, ColumnDate, ColumnInteger, getLog } from "@rmf/sharedlibrary";
import { SqlServerDataType, SQLServerDataTypeString } from "./definition";
import { iSequence } from "@rmf/drivers/source/database/utility";

const logger=getLog("local")
const glo=getLog();

export function isSqlServerType(s:string): s is SqlServerDataType{
    return SQLServerDataTypeString.map<string>(s=>s).indexOf(s.toLowerCase())>=0;
}

export function get_param(req:Request, seq:iSequence,types:data_type[]){
    seq.parameters.forEach((rw,i)=>{
        var typ:TediousType=TYPES.Null;
        
        if(rw.value!==null){
            switch(typeof rw.value){
                case "bigint":typ=TYPES.BigInt;break;
                case "boolean":typ=TYPES.TinyInt;break;
                case "number":typ=Number.isInteger(rw.value)?TYPES.Int:TYPES.Float;break;
                case "string":typ=TYPES.VarChar;break;
                case "undefined":typ=TYPES.Null;break;
                default:
                    if(rw.value instanceof Date)typ=TYPES.DateTime;break;
            }
        }else{
            const st = types[i];
            switch(st){
                case "boolean":typ=TYPES.TinyInt;break;
                case "date":typ=TYPES.DateTime;break;
                case "number":typ=TYPES.Float;break;
                case "integer":typ=TYPES.Int;break;
                default:typ=TYPES.VarChar;;
            }
        }
        req.addParameter(rw.name,typ,rw.value);
    })
}



export function Convert(s:string):data_type{
    switch(s){
        case "Binary":
        case "TVP":
        case "UDT":
        case "UniqueIdentifier":
        case "VarBinary":
        case "Image":
        case "Null":
        
        case "Xml": 
        logger.error(s);
                    return "string"
        //throw new Error("unsupported data type")
            
        case "BigInt":
        case "Bit":
        case "Int":
        case "SmallInt":
        case "TinyInt": return "integer"
        
        case "Date":
        case "DateTime2":
        case "DateTime":
        case "DateTimeOffset":
        case "SmallDateTime":
        case "Time":return "date"
        
        case "Decimal":
        case "Float":
        case "Money":
        case "Numeric":
        case "Real":
        case "SmallMoney":return "number"

        case "NChar":
        case "NText":
        case "NVarChar":
        case "Text":
        case "VarChar":
        case "Char":return "string"   
    }
    if(s.endsWith("N")){
        return Convert(s.substring(0,s.length-1));
    }
    return "string"
}

export function nodeType(name:string, t:SqlServerDataType, pk?:boolean, len?:number):ColumnDefinition{
    switch(t.toLowerCase()){
        case "nvarchar":
        case "varchar": return new ColumnString(name,"string",len||260,!!pk );
        case "text": return new ColumnString(name,"multiline",undefined,!!pk);
        case "decimal":
        case "numeric":
        case "float":return new ColumnFloat(name,!!pk);
        case "uniqueidentifier":return new ColumnString(name,"string",64,!!pk)
        case "datetime":return new ColumnDate(name,!!pk);
        case "tinyint":
        case "bigint":
        case "smallint":
        case "int":return new ColumnInteger(name,!!pk);
    }
    return new ColumnString(name,"multiline",undefined,!!pk);
}
export function take(_sql:string){
    const st1 = _sql.toLowerCase();
    const st = st1.indexOf("create table");
    const st2 = st1.indexOf("create ",st+1);
    const sql = _sql.substring(st,st2<0?undefined:st2);

    var m = sql.indexOf("(");
    var n1 = sql.lastIndexOf(")")
    var n2 = sql.lastIndexOf("CONSTRAINT")
    const n=n2<0?n1:n2;
    const name = sql.substring(12,m).trim();
    const x1 = sql.substring(m+1,n).split(',').map(k=>k.trim()).filter(x=>x.startsWith('['));
    const x = x1.map<ColumnDefinition>(a=>{
        
        var k = a.indexOf("]");
        var m = a.indexOf(']',k+1);
        var f1 = a.substring(1,k).trim();
        var f3 = a.substring(k+3,m).trim().toLowerCase() ;
        const f4 = isSqlServerType(f3)?f3:null;
        if(f4===null)throw new Error("data type for SQL server, "+f3);
        const tag = a.substring(m+1);
        if(tag.indexOf(')')>=0){
            var t = (tag.substring(1,tag.indexOf(')')))
            return nodeType(f1,f4,false,parseInt(t));
        }
        return nodeType(f1,f4,false);
    });
    
    var s = name.indexOf(".");
    
    
    const u = name.indexOf('[');
    const arr : string[] = [];
    if(u===0){
        const ed = name.indexOf(']',u);
        arr.push(name.substring(1,ed));
        if(s>ed){
            const ss = name.substring(s+1).trim();
            if(ss.startsWith("[") && ss.endsWith("]")){
                arr.push(ss.substring(1,ss.length-1));
            }else{
                arr.push(ss);
            }
        }
    }else{
        arr.push(s<0?name:name.substring(0,s) );
        if(s>=0){
            const ss = name.substring(s+1).trim();
            if(ss.startsWith("[") && ss.endsWith("]")){
                arr.push(ss.substring(1,ss.length-1));
            }else{
                arr.push(ss);
            }
        }
    }

    if(n2){
        const st = sql.indexOf("(",n2);
        const ed = sql.indexOf(")",st);
        const stm = sql.substring(st+1,ed);
        stm.split(",").forEach(x1=>{
            const y = x1.trim();
            if(y.startsWith("[")){
                const q = y.indexOf("]");
                const qq = y.substring(1,q).trim();
                x.filter(q=>q.name===qq).forEach(x=>x.PK=true);
            }
        })

    }
    glo.log("created table", arr[arr.length-1]);
    return {
        name:arr[arr.length-1],field:x, schema: arr.length>1?arr[0]:""
    }
}