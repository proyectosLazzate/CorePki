var fs          = require('fs')
var  axios= require( 'axios');

function sendMessage(message) {
    let data = JSON.stringify({
        "mensaje": ` {**ERROR:${message},Server: °°.°°°.°07.86 , name:PKI_1}`,
        "numero_destino": "0984114217"
      });
      
      let config = {
        method: 'post',
        maxBodyLength: Infinity,
        url: 'http://54.189.63.53:9600/notificacion_v2',
        headers: { 
          'Content-Type': 'application/json'
        },
        data : data
      };
      
      request(config)
      .then((response) => {
        console.log(JSON.stringify(response.data));
      })
      .catch((error) => {
        console.log(error);
      });
}

module.exports = {
    sendMessage: sendMessage
}