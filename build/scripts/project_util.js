//This script is to repeat commands for each project folder during copiling and installation of package during containerisation of services.

const path = require("path")
const fs = require("fs");
const sp = require("child_process")
const os = require("os")
const [,,_dir, ...__inst] = process.argv;

if(!_dir)process.exit(1);

const dd = _dir.split("?")
const dir = dd[0]?.length?dd[0]:process.cwd();
const fil = dd.slice(1)
const f = (__inst||[]).reduce((p,c)=>{
    if(p[1].length){
        p[1].push(c);
        return p;
    }
    p[c.startsWith("-")?0:1].push(c);
    return p;
},[[],[]]);
const inst=f[1];
const QUICK = f[0].indexOf("-q") >= 0;
fs.readdir(dir,(err, data)=>{
    err && console.error(err);
    if(data.length===0)return;
    const y=data.map(x=>()=>new Promise(res=>{
        if(fil.length && fil.indexOf(x)<0)return res();
        const p = path.join(process.cwd(),dir,x);
        var nwDir = path.dirname(process.execPath);
        fs.stat(p,(err, stat)=>{
            if(!stat || !stat.isDirectory()){
                return res();
            }
            console.log(path.resolve(nwDir,inst[0]),inst,p)
            console.log("running", ...inst)
            const y = os.platform()==="win32"?
                sp.spawn("cmd.exe",["/c",...inst],{cwd:p}):
                 sp.spawn(inst[0],inst.slice(1), {cwd: p, env:process.env});
            y.stdout.on("data",(msg)=>{
                console.debug(msg.toString())
            })
            y.stderr.on("data",(msg)=>{
                console.error(msg.toString())
            })
            y.on("exit",code=>{
                if(code!==0)console.error(inst);
                res();
            })
        })

    }));
    if(QUICK){
        //running function concurrently
        Promise.all(y.map(e=>e())).finally(()=>{
            console.log("DONE_QUICK");
        })
    }else{
        //running function sequentially
        y.reduce((p,c)=>{
            return new Promise(res=>{
                p.finally(()=>{
                    c().finally(()=>{
                        res();
                    })
                })
            })
        },Promise.resolve()).finally(()=>{
            console.log("DONE")
        })
    }
})
