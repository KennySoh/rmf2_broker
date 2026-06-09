const { spawn } = require("child_process");
const fs = require("fs")
const path = require("path")

const root = process.cwd()+"/source";

function readDir(d){
    return new Promise(res=>{
        fs.readdir(d,(err, data)=>{
            const yy = (data||[]).map(file=>{
                return new Promise(rres=>{
                    if(file==="node_modules")return rres([])
                    
                    fs.stat(path.join(d,file),(err, stat)=>{
                        if(stat.isFile()){
                            if(file.endsWith(".ts")){
                                return fs.readFile(path.join(d,file),{encoding:"utf-8"},(err,dd)=>{
                                    if(dd?.startsWith("//WORKER_THREAD")){
                                        rres([path.join(d,file)]);
                                    }else{
                                        rres([]);
                                    }
                                })
                                
                            }else{
                                rres([]);
                            }
                        }else{
                            if(stat.isDirectory()){
                                return readDir(path.join(d,file)).then(k=>rres(k));
                            }
                            return rres([])
                        }
                    })

                });
            });
            Promise.all(yy).then(k=>{
                const u = k.reduce((x,y)=>{
                    if(y.length)x.push(...y);
                    return x;
                },[]);
                res(u)
            });

        })
    });
}
readDir(process.cwd()).then(a=>{
    function pf(filename){
        return ()=>new Promise(Res=>{
            if(filename.endsWith(".ts"))filename=filename.substring(0,filename.length-3)
            const sp = spawn("node", ["../../node_modules/webpack/bin/webpack.js","--config","./webpack.config.2.js"],{
                env:{
                    NODE_OPTIONS:"--openssl-legacy-provider",
                    FILENAME:filename?.length?filename.substring(root.length) :""
                }
            })
            sp.stdout.on("data",(d)=>console.log(d.toString("utf-8")))
            sp.on("exit",()=>{
                Res();
            })
        });
    }
    a.push("");
    const y=a.map(x=>pf(x));
    y.reduce((p,c)=>new Promise(res=>{
        p.finally(()=>{
            c().finally(()=>{
                res();
            })
        })

    }),Promise.resolve()).finally(()=>{
        
        console.log("done")
    })

})