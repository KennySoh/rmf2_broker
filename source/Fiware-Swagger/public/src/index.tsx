import React from "react"
import dom from "react-dom/client"
import {INFO,JS_TYPE} from "../../source/utility"
import "./index.css"
import io from "socket.io-client"
import "bootstrap/dist/css/bootstrap.css"
import {
     Nav, NavItem, NavLink, Table,
     ListGroup, ListGroupItem, Button, ListGroupItemHeading, ListGroupItemText, 
     Container,
     Collapse,
     Navbar,
     NavbarBrand,
     NavbarToggler,
     Col,
     Row} from "reactstrap"
import {
     createBrowserRouter,
     RouterProvider, Link, Route, Routes
     } from "react-router-dom";
     import { BrowserRouter } from "react-router-dom";
     import SwaggerUI from "swagger-ui-react"
     import "swagger-ui-react/swagger-ui.css"
import { JsonObject } from "swagger-ui-express"

     
const INDEX=window.location.origin.indexOf(":",7);
const ROOT = INDEX < 0 ? window.location.origin : window.location.origin.substring(0,INDEX);
 interface Level {
     colour: string;
     level: number;
     levelStr: string;
}
interface LoggingEvent  {
  categoryName: string; // name of category
  level: Level; // level of message
  data: any[]; // objects to log
  startTime: Date;
  pid: number;
  context: any;
  cluster?: {
    workerId: number;
    worker: number;
  };
  service?:string
  /**
   * The first Error object in the data if there is one
   */
}
function Render(){


     React.useEffect(()=>{
          fetch("/folder").then(d=>{
               d.json().then(x=>{
                    setList(x);
               }).catch(e=>{
                    alert("invalid response");
               })
          }).catch(()=>{
               alert("error fetching")
          })
     },[])

     const [list, setList]=React.useState<[string,JS_TYPE,INFO,string][]>([])

     

     const Component: {path:string,element:React.ReactNode,name:string, desc?:string}[] = [
          {path:"/", element:<Status></Status>,name:"Home", desc:undefined},
          {path:"/appLog", element:<AppLog></AppLog>,name:"Debug Loggers", desc:undefined},
          ...list.map(e=>({
               path:`/${e[0]}`, element:<SwaggerUI url={`/swagger/${e[0]}.json`}/>, name:e[1].alias||e[2].title||e[0], desc: e[2].description
          }))
     ]
     const router = createBrowserRouter( Component);

     return (
          <Container fluid className="full-height p-0" style={{overflow:"hidden"}}>
               <Navbar
               className=""
               color="dark"
               dark
               >
               <NavbarBrand href="/">
                    <img
                    alt="logo"
                    src="/robotic.png"
                    style={{
                         height: 40,
                         width: 40
                    }}
                    />
               </NavbarBrand>
               </Navbar>
               <Routes>{
                    Component.map(v=><Route path={v.path} element={
                         <Row className="full-height" style={{marginRight:"0"}}>
                         <Col className="column1" sm={2} style={{minWidth:"200px"}}>
                                   <Nav vertical>
                                   {    Component.map(v=><NavItem>
                                             <Link style={{cursor:"pointer"}} title={v.desc} to={v.path}>
                                                  {v.name}
                                             </Link>
                                        </NavItem>
                                        )                              
                                   }

                                   </Nav>
                         </Col>
                         <Col className="column2" style={{maxHeight:"calc(100% - 59px)"}}>
                              <div className="scrollable">{
                                   v.element
                              } 
                              </div>
                         </Col>
                         </Row>
                    }></Route>)
               }
               </Routes>
          </Container>

      );
};


function AppLog(){
     const [logger , setLogger]=React.useState<{time:Date,level:string,category:string,msg:string}[]>([]);
     const [upd,setLastUpd]=React.useState(0);
     const [evt,setEvent]=React.useState("");
     const [isConnected, setIsConnected] = React.useState(false);
     const [fooEvents, setFooEvents] = React.useState<  {time:Date,level:string,category:string,msg:string}|null>(null);
     const socket = io();
     React.useEffect(()=>{
          window.location.assign( "#LAST_ROW");
     },[upd])
     React.useEffect(()=>{
          function onConnect() {
               setIsConnected(true);
          }
     
          function onDisconnect() {
               setIsConnected(false);
          }
     
          function onFooEvent(value:JsonObject) {
               const a : {type: string, msg: {startTime:string, categoryName:string, data:string,level: string}} = value as any;
               if(a.type==="app_log"){
                    setFooEvents({time:new Date(a.msg.startTime), level: a.msg.level, category: a.msg.categoryName, msg: a.msg.data});
               }
          }
     
          socket.on('connect', onConnect);
          socket.on('disconnect', onDisconnect);
          socket.on('-c-swagger', onFooEvent);
     
     
          fetch("/event").then(a=>{
               a.json().then(data=>{
                    const d :  {startTime:string, categoryName:string, data:string,level: string}[] = data;
                    setLogger(d.map(c=>({time:new Date(c.startTime), level:c.level, category:c.categoryName,msg:c.data} )));

                    const section = document.getElementById(`LAST_ROW`);
        
                    if (section) {
                         setLastUpd(new Date().getTime());
                    }
               })
          })

          return ()=>{
               socket.off('connect', onConnect);
               socket.off('disconnect', onDisconnect);
               socket.off('foo', onFooEvent);
          }
     },[]);

     React.useEffect(()=>{
          if(fooEvents){
               const u = [...logger,fooEvents] ;
               setLogger(u);
               setLastUpd(new Date().getTime());
          }
          
     },[fooEvents])

     const display = logger.length > 50 ? logger.slice(logger.length-50) : logger;

     return <>
          
          <div>
               <h4 className="mt-2">System</h4>
               <div>{
                    evt
               }</div>

          </div>

     
          <h4 className="mt-2">Application Log</h4><Table size="sm" striped={true} hover={true} style={{fontSize:"12px"}}>
               <thead>
                    <tr><th style={{width:"70px"}}>Time</th><th style={{width:"100px"}}>Category</th><th style={{width:"70px"}}>Level</th><th>Message</th></tr>
               </thead>
               <tbody>
               {
               (display||[]) .map(x=>{
                    //return <li className={x.color} style={{color: x.color }}><span>{ x.level}</span> {x.msg} <sub>{x.time.toTimeString().substring(0,8)}</sub></li>
                    if(x){
                         return <tr className={x.level} ><td>{x.time.toTimeString().substring(0,8)}</td>
                              <td>{x.category}</td><td>{x.level}</td><td>{x.msg}</td>
                         </tr>
                    }else{
                         return <tr><td colSpan={4}>&nbsp;</td>
                         </tr>
                    }
               })
               }</tbody>
          </Table>
          <span id="LAST_ROW">Last Update : {new Date(upd).toTimeString()}</span>
     </>
}

function Status(){
     const st = React.useState<{time:string,data:
          {[key:string]:{name:string,desc?:string, status:boolean, port:  { port:number,exposed?:number, web?:string}[]}} 
     }>({time:"", data:{}});
     React.useEffect(()=>{
          const e=setInterval(()=>{
               fetch("/status").then(o=>{
                    o.json().then(x=>{
                         st[1](x);
                    })
               })
          },10000)
          fetch("/status").then(o=>{
               o.json().then(x=>{
                    st[1](x);
               })
          })
          return ()=>{
               clearInterval(e);
          }
     },[]);

     return <><h4>Application Status</h4><Table>
     <thead>
          <tr><th>Name</th><th>Host</th><th>Port</th><th>Exposed</th><th>Status</th></tr>
     </thead>
     <tbody>
     {
     Object.entries(st[0].data).map(x=>{
          //return <li className={x.color} style={{color: x.color }}><span>{ x.level}</span> {x.msg} <sub>{x.time.toTimeString().substring(0,8)}</sub></li>
          return <tr ><td>{x[1].name}</td>
               <td>{x[0]}</td><td>{x[1].port.map(x=>x.port).join(", ")}</td><td><ul>
                    {x[1].port.map(x=>{
                         return <li>{
                              x.web ? <a href={`${ROOT}:${x.exposed}${x.web}`}>{x.exposed}</a> : <span>{x.exposed}</span>
                         }</li>
                    })}
               </ul></td><td className={x[1].status?"text-info":"text-danger"}>{x[1].status?"online":"offline"}</td>
          </tr>
     })
     }</tbody>
</Table><span id="LAST_ROW">Last Update {st[0].time}</span>
</>

}

const main=document.getElementById("root");
if(main){
     const r = dom.createRoot(main);
     r.render(
          <BrowserRouter>
     <Render/>
     </BrowserRouter>)
}