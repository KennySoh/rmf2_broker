import { parentPort, workerData } from 'worker_threads';

import { resolve } from 'dns';

resolve(workerData as string,(err, d)=>{
    parentPort?.postMessage(d?.[0]||"");
});

// send the hashedArray to the parent thread

