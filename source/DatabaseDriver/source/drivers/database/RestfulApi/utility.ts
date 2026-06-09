import { ServerConfig } from "./DatabaseServer";

export type AUTH_TYPE={type:"jwt",key:string,expiry?:[number,number],refresh?:string}|{type:"none",key:"ok"}|{type:"error",key:string};

function oidcGetToken(config:ServerConfig){
    const urlencoded = new URLSearchParams({
        username: config.auth.userId,
        password: config.auth.password,
        client_id: config.auth.ClientId || "OrcaHub_App",
        client_secret: config.auth.ClientSecret||"",
        grant_type: "password",
        scope: config.auth.scope || "email profile roles offline_access openid"
    });
    const myHeaders = new Headers({
        "Content-Type": "application/x-www-form-urlencoded"
    });
    const requestOptions : any= {
        method: 'POST',
        headers: myHeaders,
        body: urlencoded,
        redirect: 'follow'
    };
    return new Promise<AUTH_TYPE>(res=>{
        fetch(`${config.auth.authUrl}/connect/token`, requestOptions).then(x=>{
            x.text().then(o=>{
                try{
                    const ee:{access_token?:string,expires_in:number|null,refresh_token?:string} = JSON.parse(o)
                    if(!ee.access_token)return res({type:"error",key:"wrong key"})
                    
                    res({type:"jwt", key:ee.access_token, expiry: ee.expires_in?[new Date().getTime()+ee.expires_in*500,new Date().getTime()+ee.expires_in*1000]:undefined,refresh:ee.refresh_token});
                }catch(err){
                    res({type:"error",key:`${err}`});
                }
            })
        }).catch((err)=>{
            res({type:"error",key:`${err}`});
        })
    })  
}
function refreshToken(config:ServerConfig,refresh:string){
    const urlencoded = new URLSearchParams({
        client_id: config.auth.ClientId || "OrcaHub_App",
        client_secret: config.auth.ClientSecret||"",
        grant_type: "refresh_token",
        refresh_token:refresh
    });
    const myHeaders = new Headers({
        "Content-Type": "application/x-www-form-urlencoded"
    });
    const requestOptions : any= {
        method: 'POST',
        headers: myHeaders,
        body: urlencoded,
        redirect: 'follow'
    };
    return new Promise<AUTH_TYPE>(res=>{
        fetch(`${config.auth.authUrl}/connect/token`, requestOptions).then(x=>{
            x.text().then(o=>{
                try{
                    const ee:{access_token?:string,expires_in:number|null,refresh_token?:string} = JSON.parse(o)
                    if(!ee.access_token)return res({type:"error",key:"wrong key"})
                    res({type:"jwt", key:ee.access_token, expiry: ee.expires_in?[new Date().getTime()+ee.expires_in*500,new Date().getTime()+ee.expires_in*1000]:undefined,refresh:ee.refresh_token});
                }catch(err){
                    res({type:"error",key:`${err}`});
                }
            })
        }).catch((err)=>{
            res({type:"error",key:`${err}`});
        })
    })  
}

export function getHeader(config:ServerConfig,auth?:AUTH_TYPE){
    return new Promise<AUTH_TYPE>(res=>{
        if(config.auth.authUrl?.length){
            const cur=new Date().getTime();
            const e = (auth?.type==="jwt" && auth.expiry ) ?
                (cur < auth.expiry[0] && auth.refresh ? refreshToken(config,auth.refresh) : oidcGetToken(config) ):
                oidcGetToken(config);
            return e;
        }else{
            res({type:"none",key:"ok"});
        }
    })
}