
import { DbDriver, TableDataDB } from "@rmf/drivers";
import { Broadcast } from "@rmf/sharedlibrary";
import fs from "fs"
import path from "path"
import "@rmf/databasedriver"
const p=path.resolve(__dirname,"../package.json")

const DRS = Object.keys(DbDriver.drivers);

const SEL = DRS.filter(k=>k.toLowerCase()===process.argv[2]?.toLowerCase())[0]

if(!SEL){
    console.log("please enter \n",DRS);
}

const dr = DbDriver.drivers[SEL]; 
let func = null;
if(process.argv[3]){
    const q = fs.createWriteStream(process.argv[3],{encoding:"utf-8"});
    func =(...t:any[])=> q.write(t.map(x=>`${x}`).join("")+"\n",()=>{});
}
const af = func||console.log;

fs.readFile(p,{encoding:"utf-8"},(err, data)=>{
    const x = JSON.parse(data).dependencies||{};
    Promise.all(Object.keys(x).map(k=>new Promise<void>(rr=>{
        import(k).then((seed?:{seed?:((broadcast?:Broadcast)=>void)})=>{
            console.log("loading sseed",k, seed?.seed)
            if(seed?.seed){
                seed.seed(()=>{ });
                rr();
            }else{
                rr();
            }
        }).catch(x=>{
            console.error(x);
            rr();
        })
    }))).finally(()=>{
        const y = TableDataDB.all_avail.reduce((p:KeyValuePair<KeyValuePair<TableDataDB<any>>>,a)=>{
            if(a.isView)return p;
            p[a.schema||""] = p[a.schema||""] || {};
            p[a.schema||""][a.table] = a;
            return p;
        },{});
        console.log(Object.keys(y));
        Object.entries(y).forEach(schema=>{
            Object.entries(schema[1]).forEach(t=>{
                console.log("-- ",schema[0],"\t----\t", t[0] );
                af(dr.createSql(t[1]));
            })
        })
    
    })
})

