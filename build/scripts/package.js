//This script is to repeat commands for each project folder during copiling and installation of package during containerisation of services.

const path = require("path")
const fs = require("fs");
const [,, ...__inst] = process.argv;





return fs.readFile(path.join(__dirname,"package.json"),{encoding:"utf-8"},(err, data)=>{
    const {version} = JSON.parse(data);
    fs.readdir(path.join(__dirname,"source"),{encoding:"utf-8"},(err, data)=>{
        if(!data?.length)return;
        const ver = __inst[0] || version;
        const isPrivate = !!__inst.filter(x=>x.toLowerCase()==="-private").length
        console.log("version = ",ver)
        console.log("module  = ",data.join(", "))
        Promise.all(data.map(x=>new Promise(r=>{
            const pp=path.join(__dirname,"source",x,"package.json");
            fs.readFile(pp,{encoding:"utf-8"},(err, data)=>{
                if(!data)return r();
                fs.stat(path.join(__dirname,"source",x,"source"),(err, dd)=>{
                    try{
                        const js=JSON.parse(data);
                        js.license="UNLICENSED"
                        js.author = {
                            "name": "Wu Sin Wah",
                            "email": "wusw@artc.a-star.edu.sg",
                            "url": "https://www.a-star.edu.sg/artc"
                        }
                        js.types = dd?.isDirectory() ? "./source":undefined
                        js.version = ver;
                        js.private =isPrivate||undefined
                        fs.writeFile(pp,JSON.stringify(js,undefined,"\t"),()=>{
                            r();
                        })
                    }catch(ex){
                        console.error(x);
                        r();
                    }
                });
            });
        }))).finally(()=>{
            console.log("DONE")
        })
        
    });
})
