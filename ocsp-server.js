/*
 * OCSP-Server via OpenSSL
 */

var spawn = require('child_process').spawn;
var log = require('fancy-log');

var ocsp;

/**
 * Function starts OpenSSL server
 */
var startServer = function() {
    return new Promise(function(resolve, reject) {
        log("Starting OCSP server ...")

        ocsp = spawn('openssl', [
            'ocsp',
            '-index', 'index.db',
            '-port', global.config.server.ocsp.port,
            '-rsigner', 'ocsp/ocsp.crt',
            '-rkey', 'ocsp/ocsp.key',
            // '-rsigner', 'ocsp/ocsp.crt',
            // '-rkey', 'ocsp/ocsp.key.pem',
            '-CA', 'ca-chain.crt',
            '-passin', 'pass:'+global.config.ca.intermediate.ocsp.passphrase ,
            '-text',
            '-sha256',
         ], {
            cwd: global.paths.pkipath + 'intermediate',
            detached: true,
            shell: true
        });
        
        // Enter ocsp private key password
        ocsp.stdin.write(global.config.ca.intermediate.ocsp.passphrase + '\n');

        log(">>>>>> OCSP server is listening on " + global.config.server.ip + ':' + global.config.server.ocsp.port + " <<<<<<");

        resolve();

        ocsp.on('error', function(error) {
            log("OCSP server startup error: " + error);
        });

        ocsp.on('close', function(code){
            if(code === null) {
                log("OCSP server exited successfully.");
            } else {
                log.error("OCSP exited with code " + code);
            }
        });
    });
};


var stopServer = function() {
    ocsp.kill('SIGHUP');
    log("OCSP server stopped.");
};


module.exports = {
    startServer: startServer,
    stopServer: stopServer
}
