import path from "path"
let dd = "";
export function init(dir:string){
    console.log("Initial thread file location", dir, process.env.COMPILED_MODE);
    dd=dir;
}
function x(current:string,relPath:string|null){
    return process.env.COMPILED_MODE==="PRODUCTION" ?  dd: current ;
}

export function getRoot(current:string,relPath:string|null){
    const xa=relPath ? path.resolve(x(current,null),relPath): path.resolve(x(current,null));
    return xa;
}