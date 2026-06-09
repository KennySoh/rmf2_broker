var amqp = require('amqplib/callback_api');
const exchange = "@RECEIVE@";
amqp.connect('amqp://localhost', function(error0, connection) {
    if (error0) {
        console.error(error0)
      throw error0;
    }
    connection.createChannel((err, ch)=>{
        if(err)console.error(err);
        ch.assertExchange(exchange,"fanout", {durable:true}, (err,ex)=>{
            var o = ("".padStart(500,",")).split(",").map((x,i)=>{
                var id = `${i}`.padStart(4,"0");
                id = id.substring(4-id.length)
                return Buffer.from(JSON.stringify( {
                    "id":"urn:"+id, "type":i % 2?"test":"dummy","payload":id, time: new Date().getTime()
                }));
            })
            o.forEach(msg=>{
                console.log("SENDING",msg.length)
                ch.publish(exchange,"", msg);
            })
            setTimeout(()=>{
                connection.close(()=>{
                    console.log("OKM");
                })      
            },1000);
        });
    })
});