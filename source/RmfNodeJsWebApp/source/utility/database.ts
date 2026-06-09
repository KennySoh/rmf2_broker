import { encrypt, decrypt, ColumnDefinition, ComplexModel, getGenericConfig, getConfigColumn, getLog, SYSTEM_CONSTANT } from "@rmf/sharedlibrary";
import readline  from "readline"
import fs from "fs"
import { DbDriver, PublishDriverFactory, StreamDriverFactory } from "@rmf/drivers";
import { DatabaseConfig } from "@rmf/drivers/source/database/utility";
import { StreamConfig } from "@rmf/drivers/source/streamer/driver";
import { PublishConfig } from "@rmf/drivers/source/publisher/driver";
const logger=getLog();


function testConfig(driv:string, config:DatabaseConfig){
	const driver = Object.entries(DbDriver.drivers).filter(x=>x[0].toLowerCase()===driv.trim().toLowerCase())[0]
	return new Promise<void>((res, rej)=>{
		if(!driver)logger.debug(Object.keys(DbDriver.drivers),"............",driv.trim())
		driver[1].connect(config).then(c=>{
			c.close().finally(()=>{
				res();
			})
		}).catch(()=>{
			rej("unable to connect, please remove <systemdb.config to change connection")
		})
	})
}



function getConfig<T=DatabaseConfig|StreamConfig>(columns:(ColumnDefinition|ComplexModel)[], init:T, config:KeyValuePair<string|undefined>):T{
	Object.entries(config).reduce((p:KeyValuePair<any>,c)=>{
		p[c[0].toLowerCase()]=c[1];
		return p;
	},{});
	return columns.reduce((pp: any, c)=>{
		const val = config[c.name.toLowerCase()]
		const p=pp as KeyValuePair<any>
		if(c.name in (init as any))return p; 
		p[c.name] = getConfigColumn(c,val);
        return p;
	},init)
}

export function getConnectionConfig(str:string):{name:string, driver: string, config: DatabaseConfig}|null{
    const {driver,config}=getGenericConfig(str)
    const _driver = Object.entries(DbDriver.drivers).filter(x=>x[0].toLowerCase()===driver.toLowerCase())[0];
    if(!_driver){
		logger.error("DB Driver not found",driver,Object.keys(DbDriver.drivers) )
		return null;
	}const dbdriver = _driver[1];
    const cfg = getConfig<DatabaseConfig>(dbdriver.config(),{host:config.host||""},config);
    return {driver: _driver[0], name: config.name||(config.host+_driver[0]), config: cfg};
}
export function getStreamConfig(str:string):{name:string, driver:string, config: StreamConfig}|null {
	const {driver,config}=getGenericConfig(str)
	const _driver = Object.entries(StreamDriverFactory.driver).filter(x=>x[0].toLowerCase()===driver.toLowerCase())[0];
	if(!_driver){
		logger.error("Stream Driver not found",driver,Object.keys(StreamDriverFactory.driver) )
		return null;
	}
    const dbdriver = _driver[1];
    const cfg = getConfig<StreamConfig>(dbdriver.parent,{url:config.url||"",topics:config.topics?config.topics.split(","):[]},config);
	return {driver: _driver[0], name: config.name||(config.host+_driver[0]), config: cfg};
}
export function getPublishConfig(str:string):{name:string, driver:string, config: PublishConfig}|null {
	const {driver,config}=getGenericConfig(str)
	const _driver = Object.entries(PublishDriverFactory.driver).filter(x=>x[0].toLowerCase()===driver.toLowerCase())[0];
	if(!_driver){
		logger.error("Publish Driver not found",driver,Object.keys(PublishDriverFactory.driver) )
		return null;
	}
    const dbdriver = _driver[1];
    const cfg = getConfig<PublishConfig>(dbdriver.parent,{
		url:config.url||"",
		polling: config.polling?parseInt(config.polling):0 ,
		filter:config.filter?.toUpperCase()==="Y",
		topics:config.topics?config.topics.split(","):[],},config);
	return {driver: _driver[0], name: config.name||(config.host+_driver[0]), config: cfg};
}
/**
 *     url:string
    polling:number,
    filter:boolean
    topics:string[]
 */