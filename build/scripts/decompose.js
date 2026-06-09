//to get information from compose.yaml to retrieve container information. It is only used for creation of image

const yaml=require("js-yaml")
const fs=require("fs")
require("dotenv").config();



function escapeRegExp(str){
    return str.replace(/([.*+?^=!:${}()|\[\]\/\\])/g, "\\$1");
}

/**
 * Replace a string from the old string with the new string
 * @param source The input string 
 * @param find The string to be replaced
 * @param replace New string that will replace teh found string segment
 * @returns Final string after the replacement
 */
function replaceAll(source, find, replace){
    return source.replace(new RegExp(escapeRegExp(find),"g"),replace);
}
function find(source, rule){
    if(!source)return false;
	return new RegExp("^" + rule.split("*").map(escapeRegExp).join(".*") + "$").test(source);
}



function setenv(a){
    
    if(typeof a==="object"){
        if(Array.isArray(a)){
            return a.map(m=>setenv(m));
        }else{
            return Object.entries(JSON.parse(JSON.stringify(a))).reduce((p,c)=>{
                p[c[0]]=setenv(c[1])
                return p;
            },{})
            return a;
        }
    }
    if(typeof a==="string"){
        return Object.entries(process.env).reduce((p,k)=>{
            return replaceAll(p,"${"+k[0]+"}",k[1]);
        },a)
        
    }else{
        return a;
    }
    
}

fs.readFile("./compose.yaml",(err, data)=>{
    if(err){
        console.error(err);
        process.exit(1);
    }
    const js=yaml.load(data);
    const port = Object.entries(js.services).map(x=>{
        const m = Object.values((x[1].networks||[])||[]).filter(x=>!!x && typeof x!=="string").map(x=>x.aliases).join(", ")
        const p=(x[1].ports||[]).map(a=>{
            const x=a.split(":");
            return {exposed:x[0], actual:x[1]}
        })
        return {
            name:x[0], host: `${m.length?m: x[0]}`, port: p, desc: x[1].labels?.description
        }
    })
    fs.writeFile("./services.json",JSON.stringify(setenv(port),undefined,"  "),{encoding:"utf-8"},()=>{

    })
})