const sp = require("child_process");
const fs = require("fs")
const os = require("os")

const [,,...__inst] = process.argv;

if(__inst[0]==="md"){
    Promise.all(__inst.slice(1).map(x=>new Promise(a=>{
        fs.mkdir(x, {recursive:true},()=>{
            a();
        })
    }))).finally(()=>{
        console.log("created directory",__inst.slice(1))
    })
}else{

    console.log("RUNNING COMMAND")

    function escapeRegExp(str){
        return str.replace(/([.*+?^=!:${}()|\[\]\/\\])/g, "\\$1");
    }
    const dte = new Date();
    const YR =`${dte.getFullYear()}`
    const MON=`${dte.getMonth()+1}`.padStart(2,"0");
    const DAY=`${dte.getDate()}`.padStart(2,'0');
    const HR =`${dte.getHours()}`.padStart(2,'0');
    const MIN=`${dte.getMinutes()}`.padStart(2,'0')

    const f = Object.entries(process.env).reduce((x,y)=>{
        x[`{${y[0]}}`]=y[1];
        return x;
    },{
        "{DATE}":`${YR}${MON}${DAY}`,
        "{TIME}":`${HR}${MIN}`,
        "{DT}":`${YR}${MON}${DAY}-${HR}${MIN}`
    });

    const inst = __inst.map(c=>{
        return Object.entries(f).reduce((x,y)=>replaceAll(x,y[0],y[1]),c);
    })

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

    console.log("running [",inst.join(" "),"]")
    const p=process.cwd();
    const y = os.platform()==="win32"?
        sp.spawn("cmd.exe",["/c",...inst],{cwd:p}):sp.spawn(inst[0],inst.slice(1), {cwd: p, env:process.env});
    y.stdout.on("data",(msg)=>{
        console.debug(msg.toString())
    })
    y.stderr.on("data",(msg)=>{
        console.error(msg.toString())
    })
    y.on("exit",code=>{
        process.exit(code);
    })

}