import express from "express"

export interface ProtectResponse<S extends string> {
    type: S,
    name:string
}

export abstract class Protection<U extends string, T extends ProtectResponse<U>> {
    constructor(){

    }
    abstract protect(req:express.Request, resp:express.Response,next:express.NextFunction):Promise<T>
}