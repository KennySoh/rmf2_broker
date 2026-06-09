import { TableDataDB, DbConnection, CustomTable, NumberSequence } from "@rmf/drivers";
import {isElement, ColumnBoolean, ColumnDate, ColumnDefinition, ColumnFloat, ColumnInteger, ColumnString, get_filter, getLog, ColumnOptions, ComplexModel, ColumnComplex } from "@rmf/sharedlibrary";
import { SavedQuery, iSavedQuery } from "../entities/system";

const logger=getLog();

export type QueryFunctions = Source|Join|Filter|Aggregation|SqlSource|QuerySource|Array2Dict;

export type Source = {
    connection: string, schema:string, table: string, crteria?:QueryCriteria, mode:"table",newColumn?:KeyValuePair<string>
}
export type QuerySource = {
    mode:"query", query:string
}
export type SqlSource = {
    connection: string, mode:"sql",sql:string
}
export type Join = {
    mode: "normal"|"outer",  key: KeyValuePair<string>, childName:string, hierarchy?:boolean, left: QueryFunctions, right:QueryFunctions
}
export type Filter = {
    source: QueryFunctions, criteria: QueryCriteria,mode:"filter",newColumn?:KeyValuePair<string>
}
export type Array2Dict = {
    source: QueryFunctions, key:string, value:string,mode:"keyvalue" , column:string, name?:string
}

export type Aggregation = {
    source: QueryFunctions, GroupBy?:string[], Func: KeyValuePair<{[k in "Min"|"Max"|"Range"|"Count"|"Avg"|"Sum"]:string[]|string|null|undefined}>,mode:"agg"
}



function GetTable(connStr:string, schema: string, table:string):Promise<TableDataDB<any>>{
    const _conn = DbConnection.connections[connStr];
    const t = _conn.driver.table(schema,table);
    return new Promise((res,rej)=>{
        _conn.connect().then((conn)=>{
            conn.raw_search("select * from "+t,new NumberSequence()).then(x=>{
                conn.close().finally(()=>{
                    res(new CustomTable(connStr,table,schema,true,false,(x?.column||[]).map<ColumnDefinition>(u=>{
                        switch(u.type){
                            case "boolean":return new ColumnBoolean(u.name,false);
                            case "date":return new ColumnDate(u.name);
                            case "integer":return new ColumnInteger(u.name);
                            case "number":return new ColumnFloat(u.name);
                            case "array":{
                                return new ColumnOptions(u.name,[]);
                            }
                            case "object":return new ColumnComplex(u.name,[]);
                        }
                        return new ColumnString(u.name,u.len?"string":"multiline",u.len);
                    })));
                });
            }).catch(rej);
        }).catch(rej)
        
    })
}
function CalSql(source:SqlSource):Promise<JSONObject[]>{
    return new Promise((res,rej)=>{
        const _conn = DbConnection.connections[source.connection];
        _conn.connect().then(conn=>{
            if(!conn)return rej("cannot get connection");
            conn.raw_search(source.sql,new NumberSequence()).then((data:{data:any[]}|null)=>{
                res(data?.data||[] as JSONObject[]);
            })
        }).catch(()=>{
            rej();
        })
    })
}
function CalQuery(source:string):Promise<JSONObject[]>{
    return new Promise((res,rej)=>{
        try{
            (SavedQuery.instance||new SavedQuery(()=>{})).read({criteria:{key:"id",doc:{key:"$eq",doc:source}}},undefined,true).then((d:DataResult<iSavedQuery>)=>{
                const x=d.data[0];
                if(!x)return rej("no query record");
                const param : QueryFunctions =(x.query) as any;
                _QueryData(param).then((a)=>{
                    res(a);
                }).catch(ex=>{
                    logger.log(ex);
                    rej(ex);
                });
            }).catch(ex=>{
                logger.error(ex);
                rej(ex);
            })
        }catch(ex){
            logger.fatal(ex as any);
            rej(ex);
        }
    })
}

function CalSource(source:Source):Promise<JSONObject[]>{
    return new Promise((res,rej)=>{
        const _conn = DbConnection.connections[source.connection];
        const cg=_conn.Config;
        
        _conn.connect().then(conn=>{
            if(!conn)return rej("cannot get connection "+JSON.stringify(cg)+"\t"+source.connection+", ["+Object.keys(DbConnection.connections).join(",")+"]");
            //const y=TableDataDB.all_instances[source.connection]||{};
            const e=TableDataDB.all_avail.filter(x=>x.driver===source.connection && x.schema===source.schema && x.table===source.table)[0];
            (e ? Promise.resolve(e): GetTable(source.connection,source.schema,source.table)).then(table=>{
                
                table.read(source.crteria||{},source.newColumn).then(a=>{
                    res(a.data);
                }).catch((ex)=>{
                    logger.error(ex);
                    rej(ex);
                }).finally(()=>{
                    conn.close().finally(()=>{})
                })
            }).catch((ex)=>{
                logger.error(ex);
                conn.close().finally(()=>{
                    rej("unable to connect\t"+ex);
                })
            })
        }).catch(rej)
    })
}
function CalFilter(source:Promise<JSONObject[]>, criteria: QueryCriteria,newColumn?:KeyValuePair<string> ):Promise<JSONObject[]>{
    const d:JSONObject[]=[];
    const field=Object.entries(newColumn||{});
    const func = field.map<[string,Function]>(x=>{
        if(x[1].startsWith("=")){
            try{
                return [x[0], new Function("data",`return ${x[1].substring(1)}`)];
            }
            catch(ex){
                return [x[0], ()=>x[1].substring(1)];
            }
        }else{
           return [x[0],()=>x[1]]; 
        }
    })
    return new Promise((res,rej)=>{
        source.then(d=>{
            const cr=criteria.criteria;
            let o = cr ?  d.filter(x=>get_filter(cr,x)) : d;
            if(criteria.order?.field){
                const asc = criteria.order.ascending ? 1:-1
                const f = criteria.order.field;
                o = o.sort((a,b)=>{
                    const x = a[f], y=b[f];
                    if(x===null)return 1;
                    if(y===null)return -1;
                    if(isElement(x) && isElement(y)){
                        return x > y ? asc: -asc
                    }
                    return 0;
                });
            }
            if(criteria.pagination){
                const sz = criteria.pagination.page_size;
                const offset = sz * criteria.pagination.current_page;
                const last = offset + sz;
                o = o.slice(offset,last);
            }
            if(func.length){
                
                o.forEach(d=>{
                    func.forEach((x,i)=>{
                        try{
                            d[x[0]]=func[i] ? x[1](d) : null;
                        }catch(ex){
                            d[x[0]]=ex?.toString()||"error";
                        }
                    })
                })
            }
            res(o);
        }).catch(rej)
    })
}
function CalJoin(left:Promise<JSONObject[]>, right:Promise<JSONObject[]>,hierarchy:boolean|undefined, mode:"normal"|"outer", childName: string, key: KeyValuePair<string> ):Promise<JSONObject[]>{
    return new Promise((res,rej)=>{
        
        Promise.all([left,right]).then((src)=>{
            const [lsrc,rsrc] = src;
            childName = childName || "child";
            const entr=Object.entries(key);
            const dict = rsrc.reduce((p:KeyValuePair<{used:boolean, data:JSONObject[]}>,c)=>{
                const key=JSON.stringify( entr.map(x=>c[x[1]]));
                const arr = p[key]||{used:false, data: []};
                arr.data.push(c);
                p[key]=arr;
                return p;
            },{});
            if(hierarchy!==false){
                lsrc.forEach(c=>{
                    const key=JSON.stringify( entr.map(x=>c[x[0]]));
                    c[childName] = (dict[key]?.data)||[];
                    dict[key]=dict[key]||{};
                    dict[key].used=true;
                })
                if(mode==="outer"){
                    lsrc.push(...Object.entries(dict).filter(x=>x[1].used===false).map(a=>{
                        return {[childName]:a[1].data};
                    }))
                }
            }else{
                let m = lsrc.reduce((p:JSONObject[], c)=>{
                    const key=JSON.stringify( entr.map(x=>c[x[0]]));
                    const ks = dict[key];
                    if(ks)dict[key].used=true;
                    const nc = (dict[key]?.data)||[];
                    nc.length ? p.push(...nc.map(e=>{
                        return Object.entries(e).reduce((a,x)=>{
                            a[childName+'_'+x[0]] = x[1];
                            return a;
                        },Object.assign({},c));
                    })): p.push(c);
                    return p;
                },[]);
                if(mode==="outer"){
                    Object.values(dict).filter(k=>!k.used).map(a=>{
                        
                        m = a.data.reduce((x:any[],e)=>{
                            const ky = entr.reduce((p:any,c)=>{
                                p[c[0]] = e[c[1]];
                                return p;
                            },{})
                            return Object.entries(e).reduce((a,x)=>{
                                a[childName+'_'+x[0]] = x[1];
                                return a;
                            },ky);
                        },[])
                        
                    })
                    
                    
                }
                return res(m);
            }
            res(lsrc);
        }).catch((ex)=>{
            rej("join error "+ex.toString());
        })
    });
}

function CalAggre(data: Promise<JSONObject[]>, by:string[]|undefined ,Func: KeyValuePair<{[k in "Min"|"Max"|"Range"|"Count"|"Avg"|"Sum"]:string|string[]|null|undefined}>):Promise<JSONObject[]>{
    return new Promise((res,rej)=>{
        data.then(x=>{
            if(by?.length){
                const pair=x.reduce((p:KeyValuePair<JSONObject[]>,c)=>{
                    const key = JSON.stringify(by.map(x=>c[x]));
                    const k = p[key]||[];
                    k.push(c);
                    p[key]=k;
                    return p;
                },{})
                const u = Object.entries(pair).map(data=>{
                    const res:JSONObject = by.reduce((p:JSONObject,c)=>{
                        p[c]=((data[1][0])||{})[c];
                        return p;
                    },{})
                    Object.entries(Func).forEach(x=>{
                        const v1 = data[1].map(e=>e[x[0]])
                        const [key, props] = x;
                        Object.entries(props).forEach(a=>{
                            const b1:string[]|string|undefined|null=a[1];
                            const a1 = typeof b1==="string" ? [b1] : b1;
                            if(a1===undefined)return;
                            
                            const v =  a1 === null ?{"": v1.map<element_type|null>(x=>{
                                if(x===null || isElement(x))return x;
                                return `${x}`;
                            })}: a1.reduce((x:KeyValuePair<(element_type|null)[]>,y)=>{
                                    x[y] = v1.map(v=>{
                                        if(v===null || v===undefined)return null;
                                        if(isElement(v))return v;
                                        if(Array.isArray(v)){
                                            const ind = parseInt(a1[0]);
                                            if(isNaN(ind))return null;
                                            const u= v[ind];
                                            if(isElement(u) || u===null)return u;
                                            return `${u}`;
                                        }
                                        const arr = v[y];
                                        if(arr===null || arr===undefined || isElement(arr) || arr instanceof Date) return arr===undefined?null:arr;
                                        return null;
                                    });
                                    return x;
                                },{});
                            
                            Object.entries(v).forEach(col=>{
                                const akey = col[0].length ? `${key}` : `${key}-${col[0]}`;
                                const val = col[1];
                                switch(a[0]){
                                    case "Min": res[`${akey}-Min`] = val.reduce((a,b)=>a===null ? b : (b===null ? a :  a<b?a:b),val[0]);break;
                                    case "Max": res[`${akey}-Max`] = val.reduce((a,b)=>a===null ? b : (b===null ? a :  a>b?a:b),val[0]);break;
                                    case "Range":res[`${akey}-Range`] = val.reduce((a,b)=>{
                                        a[0]=a[0]===null ? b : (b===null ? a[0] :  a[0]<b?a[0]:b);
                                        a[1]=a[1]===null ? b : (b===null ? a[1] :  a[1]>b?a[1]:b);
                                        return a
                                    },[val[0],val[0]]);break;
                                    case "Count":res[`${akey}-Count`] = val.length;break;
                                    case "Sum": res[`${akey}-Sum`] = val.reduce((a:number|string|null,b)=>{
                                        const tt = typeof b;
                                        if(tt==="string" || tt==="number" ){
                                            if(a===null)return b;
                                            try{
                                                return a as any+b
                                            }catch(ex){
                                                return null;
                                            }
                                        }
                                        return null;
                                    },null);break;
                                    case "Avg": {
                                        const tot = val.reduce((a:number|null,b)=>{
                                            let tt = typeof b;
                                            if(tt==="string"){
                                                b = parseFloat(`${b}`);
                                                tt = "number"
                                            }
                                            if(tt==="number" || tt==="bigint"){
                                                if(a===null)return b;
                                                try{
                                                    return a as any+b
                                                }catch(ex){
                                                    return null;
                                                }
                                            }
                                            return null;
                                        },0);
                                        if(tot!==null){
                                            res[`${akey}-Avg`] =  tot/val.length
                                        }
                                    }break;
                                }
                            })


                            
                        
                        });
                    })

                    return res;
                });
                
                
            
                res(u);
            }

        }).catch(rej);
    })
}

function CalKeyValue(source:Promise<JSONObject[]>,column:string, key:string, value:string, name?:string):Promise<JSONObject[]>{
    return new Promise<JSONObject[]>(res=>{
        source.then(data=>{
            data.forEach(x=>{
                const v = x[column];
                let dic = {};
                if(Array.isArray(v)){
                    dic = v.reduce((a:JSONObject,b)=>{
                        if(b===null || Array.isArray(b) || isElement(b) )return a;
                        const kk=b[key],v = b[value];
                        a[`${kk}`]=v;
                        return a;
                    },{})
                }
                x[name||column+"_dict"] = dic;
            });
            res(data);
        })
    })
}

export function _QueryData(param: QueryFunctions):Promise<JSONObject[]>{
    switch(param.mode){
        case "table":return CalSource(param);
        case "sql": return CalSql(param);
        case "query":return CalQuery(param.query);
        case "normal":
        case "outer": return CalJoin(_QueryData(param.left),_QueryData(param.right),param.hierarchy,param.mode,param.childName,param.key);
        case "filter": return CalFilter(_QueryData(param.source),param.criteria,param.newColumn);
        case "agg": return CalAggre(_QueryData(param.source),param.GroupBy,param.Func);
        case "keyvalue":return CalKeyValue(_QueryData(param.source),param.column,param.key,param.value,param.name);
        default:return Promise.reject(`Error mode is not defined, <${JSON.stringify(param)} not defined}>`);
    }
}