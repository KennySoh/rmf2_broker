
import express , { Application } from "express"
import { WebApp, WebModule, MemoryCache, StreamingEvent, getConnectionConfig } from "@rmf/webAppModule";
import { getLog, ProtectResponse } from "@rmf/sharedlibrary";
import path from "path"
import fs from "fs";
import PING, { ping } from "tcp-ping"
import { fix, INFO, JS_TYPE, replaceWithEnvVars, updateSwagger,getData } from "./utility";
import { TableDataDB } from "@rmf/drivers";
import { lookup } from "dns";

const logger=getLog();

const def:any =  {
    "url": "{protocol}://{hostname}:{port}{sub}",
    "variables": {
      "protocol": {
        "enum": [
          "http",
          "https"
        ],
        "default": "http"
      },
      "hostname": {
        "default": "localhost"
      },
      "port": {
        "default": 80
      },
      "sub": {
        "default": ""
      },
    }
  };
let STATUS:{time:Date,data:KeyValuePair<{name:string,desc?:string, status:boolean, port:  { port:number,exposed?:number, web?:string}[]}>} = {time:new Date(),data:{}};
let running = false;

let _host : KeyValuePair<{name:string,desc?:string,ip:string, port:  { port:number,exposed?:number, web?:string}[]}>|null = null; 


function __getData(){
  if(_host)return Promise.resolve();
  _host = Object.entries(process.env).filter(x=>x[0].startsWith("HOST")).reduce((ap:KeyValuePair<{name:string,desc?:string,ip:string, port:  { port:number,exposed?:number, web?:string}[]}>,c)=>{
    const ENV=Object.entries(process.env);
    const NP = ENV.filter(x=>x[0].startsWith("PORT_"+c[0].toUpperCase().substring(5))).map<[string|undefined,string|undefined,string|undefined]>(en=>{
      const exp=ENV.filter(y=>y[0]===(`EXPOSED_${en[0].toUpperCase().substring(5)}`))[0];
      const exp2=exp?.[1] ? ENV.filter(y=>y[0]===(`WEB_${exp[0].toUpperCase().substring(8)}`))[0] : undefined;
      return [en[1],exp?.[1],exp2?.[1]];
    })
    if(c[1]){
      ap[c[1]] ={
          ip:"",
          name:c[0].substring(5),
          port:NP.reduce<{port:number,exposed?:number, web?:string}[]>((p,x)=>{
          if(x[0]){
            p.push({port: parseInt( replaceWithEnvVars( x[0])), exposed: x[1]?parseInt( replaceWithEnvVars(x[1])):undefined, web: x[2] });
          }
          return p;
          },[])
      };
    }
    return ap;
  },{});
  return new Promise<void>(res=>{
    fs.readFile("./services.json",{encoding:"utf-8"},(Err, data)=>{
      var tempData: {name:string,host:string,ip:string, port:{exposed:string,actual:string}[],desc?:string}[]= JSON.parse(data||"[]");
      data = replaceWithEnvVars(data||"{}");
      Err && logger.error(Err);
      const temp:{name:string,host:string,ip:string, port:{exposed:string,actual:string}[],desc?:string}[] = JSON.parse(data||"[]");
      _host = temp.reduce((x: KeyValuePair<{name:string,desc?:string, ip:string, port:  { port:number,exposed?:number, web?:string}[]}>,y,i)=>{
        const h = replaceWithEnvVars(y.host);
        if(y.port.length===0){
          var name = tempData[i];
          if(name.host.startsWith("${HOST_") && name.host.endsWith("}")) {
            var t = name.host.substring(7);
            t=t.substring(0,t.length-1);
            y.port.push({
                "exposed": "${EXPOSED_"+t+"}",
                "actual": "${PORT_"+t+"}"
            })
          }
        }

        const a = {
          host:h,name:replaceWithEnvVars(y.name),desc: y.desc?replaceWithEnvVars(y.desc):undefined,
          port: y.port.map(a=>{
            const exist = (_host||{})[h];
            const exp=a.exposed ? parseInt(replaceWithEnvVars(a.exposed)): undefined
            const web = a.exposed?.length ? (exist?.port||[]).filter(ae=>ae.exposed===exp)[0]?.web : undefined
            return {
              exposed: exp , port: parseInt(replaceWithEnvVars(a.actual)), web
             }
          })
        }
        
        x[a.host] = { desc: a.desc, port: a.port , name: a.name, ip:"" }
        return x;
      },_host||{});

      var k = Object.entries(_host).map(u=>new Promise<[string,{name:string,desc?:string, ip:string, port:  { port:number,exposed?:number, web?:string}[]}]>(rr=>{
        lookup(u[0],(ee,o )=>{
          u[1].ip = o;
          rr([u[0],u[1]]);
        })
      }));
      Promise.all(k).then(xx=>{
        _host = xx.reduce((m:KeyValuePair<{name:string,desc?:string, ip:string, port:  { port:number,exposed?:number, web?:string}[]}>,n)=>{
          m[n[0]]=n[1];
          return m;
        },{});
        res();
      });
    });
  })
}





function UpdateStatus(){
  return new Promise<{time:Date,data:KeyValuePair<{name:string,desc?:string, port:  { port:number,exposed?:number, web?:string}[]}>}>(res=>{
    
    __getData().finally(()=>{
      Promise.all(Object.entries(_host||{}).map(e=>new Promise<{host:string,status:boolean}>(res=>{
        if(e[1].port.length){
          PING.probe(e[1].ip ,e[1].port[0].port,(err, f)=>{
            console.log("PROBE",e[0],e[1].ip, e[1].port[0].port, err, f);
            return res( {host: e[0], status: !err && f });
          })
        }else{
          PING.ping({address:e[1].ip, timeout:1000},(err, data)=>{
            console.log("PING",e[0],e[1].ip, err, JSON.stringify(data.results[0]))
            return res({host: e[0], status: !err &&!data.results[0].err});
          })
        }
      }))).then(st=>{
        STATUS.time=new Date();
        STATUS.data = Object.entries(_host||{}).reduce((p,c)=>{
          p[c[0]] = {name:c[1].name, desc:c[1].desc, status:false, port: c[1].port}
          return p;
        },STATUS.data);
        st.forEach(a=>{
           if(STATUS.data[a.host])STATUS.data[a.host].status=a.status;;
        });
        res(STATUS);
        StreamingEvent.emit("@STATUS");
      })
    })
    
  });
}


export class SwaggerModule<S extends string,U extends ProtectResponse<S> > extends WebModule<S,U,{channel:string, connect:string, schema:string, table:string}>  {
    shutdown(): Promise<void> {
      clearInterval(this.timer);
      return Promise.resolve();
    }
    private logDatabase? : TableDataDB<{_id:string, startTime:Date, categoryName:string, level:string, data:string}>;
    get name(){return "swagger"}
    setupSystemDatabase(conn: any): Promise<void> {
      
      StreamingEvent.addListener(this.config.channel,(msg:string)=>{
        this.webBroadcast({type:"app_log", msg: JSON.parse(msg)}); 
      })
        return new Promise<void>((res1,rej)=>{
            
            res1();
        })
    }
    dataCallback(type: string, id: string, topic: string, host: string, data: JSONObject | JSONArray | element_type[] | element_type | Buffer, timeStamp: Date, noCommit?: boolean): void {
      logger.debug("RECEIVE IN MODULE",type,id,topic, host,data,timeStamp)
      StreamingEvent.emit("@EVENT",JSON.stringify({type,id,data,timeStamp,topic,host}));
    }
    setupWebRoute(app: Application): Promise<void> {
        return new Promise(res=>{
            fs.readFile(path.resolve(__dirname,"..", "swagger_list.json"),{encoding:"utf-8"}, (Err, data)=>{
              Err && logger.error(Err);
                const js : KeyValuePair<JS_TYPE> =fix( JSON.parse((data)));
                
                try{
                    const name=`@${this.config.channel||"APP_LOG"}`;
                    this.logDatabase = Object.values(TableDataDB.all_instances[name]||{}).filter(x=>x.schema===this.config.schema && x.table===this.config.table)?.[0] as TableDataDB<any>
                    logger.debug("setting up logger database entity");
                }
                catch(ex){
    
                }
    

                Promise.all(Object.entries(js).map(v=>new Promise<[string,JS_TYPE,INFO,string]|null>(res=>{
                  if(v[1].source.startsWith(".")){
                    v[1].source=path.resolve(__dirname,"..",v[1].source);
                  }
                  getData(v[1].source).then(x=>{
                    if(x===null)return res(null);
                      if(v[1].external){
                        v[1].external.url = replaceWithEnvVars(v[1].external.url);
                      }
                      if(v[1].internal){
                        v[1].internal.url = replaceWithEnvVars(v[1].internal.url);
                      }
                      const x1 = v[1].test ? [{url: v[1].test.url} , def] : [def];
                      x.servers=updateSwagger(v[1].external,v[1].internal,...x1);
                      /*app.use(`/doc/${v[0]}`,  swaggerUi.serveFiles(x),swaggerUi.serve, swaggerUi.setup(x, {
                        customCss:`
                          .swagger-ui .topbar , .swagger-ui > div:first-child , .swagger-ui .information-container.wrapper{  display:none;}`
                        
                      }))*/
                      app.get(`/swagger/${v[0]}.json`,(req,resp)=>{
                        resp.send(x);
                      })
                      res([v[0],v[1],x.info,v[1].alias||x.info.title]);
                  })
                }))).then((data)=>{
                    app.get("/status",(req,resp)=>{
                      if(running){
                        function cb(){
                          resp.send(STATUS);
                          StreamingEvent.removeListener("@STATUS",cb);
                        }
                        StreamingEvent.addListener("@STATUS",cb);
                      }
                      else{
                        running = true;
                        UpdateStatus().then(s=>{
                          running = false;
                          resp.send(s);
                        })
                        
                      }
                    })
                    app.get("/", (Req, resp)=>{
                        resp.sendFile(path.join(__dirname,'../public/static/index.html'));
                    })
                    app.get("/folder",(req, resp)=>{
                      resp.send(data.filter(x=>x));
                    })
                    app.get("/event/:channel?",(req:express.Request<{channel?:string},{},{},{level?:string, count?:string}>,response)=>{
                      const cr : FilterCriteria[] = [];
                      if(req.params.channel?.length){
                        cr.push({key:"categoryName", doc: {key:"$eq",doc: req.params.channel}})
                      }

                      if(req.query.level?.length){
                        cr.push({key:"categoryName", doc: {key:"$eq",doc: req.query.level}})
                      }
                      let xr:AllFilterCriteria|undefined=undefined;
                      if(cr.length){
                        if(cr.length===1){
                          xr = cr[0];
                        }else{
                          xr = {key:"$and",doc:cr};
                        }
                      }

                      if(this.logDatabase){
                        let cnt = req.query.count ? parseInt(req.query.count) : 50;
                        if(cnt < 1 || isNaN(cnt))cnt=50;
                        this.logDatabase.read({order:{field:"startTime", ascending: false}, pagination:{current_page:0, page_size: cnt},criteria:xr}).then(d=>{
                          response.send((d.data||[]).reverse());
                        }).catch((ex)=>{
                          logger.error(ex);
                          response.status(500).send("unable to process")
                        })

                      }else{
                        response.status(404).send({err:"no data"});
                      }
/*

                      (MemoryCache.instance?MemoryCache.instance.getLog(`${req.params.channel.toUpperCase()}`):Promise.resolve<string[]>([])).then(x=>{
                        const headers = {
                          'Content-Type': 'text/event-stream',
                          'Connection': 'keep-alive',
                          'Cache-Control': 'no-cache'
                        };
                        response.writeHead(200, headers);
                        x.reverse().forEach(data=>{
                          response.write(`data: ${data}\n\n`);  
                        });
                        function listenerCb(data:string){
                          response.write(`data: ${data}\n\n`);  
                        }
                        StreamingEvent.addListener(key,listenerCb);
                        req.on('close', () => {
                          StreamingEvent.removeListener(key,listenerCb);
                        });
                      })*/
                    })
                    app.use(express.static(path.join(__dirname,"../public/static")));
                    app.use((req,resp)=>{
                      resp.redirect("/")
                    })
                    res();
                });
                
                
            });
            
        })
    }
    _setup(): Promise<void> {
        return Promise.resolve();
    }
    timer!: NodeJS.Timeout;
    constructor(app: WebApp<any,any>,config:{channel:string, connect:string, schema:string, table:string}){
      super(app,config);
      UpdateStatus().finally(()=>{
        this.timer =setInterval(()=>{
          if(running)return;
          running=true;
          UpdateStatus().then(x=>{
            running = false;

          })

        },1000* 10);
      });
    }

    static create<S extends string,U extends ProtectResponse<S>> (app: WebApp<S,U>, config: Partial<{event:string, connect:string, schema:string, table:string}>){
      UpdateStatus();
      
        return new SwaggerModule(app,{
          channel:config.event||"@APP_LOG",
          connect:config.connect||process.env.LOGGER_DATABASE||"",
          schema:config.schema||"",
          table:config.table||"" });
          
    }
}
