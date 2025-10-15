/*
 * API registry for all HTTP API actions such as
 * GET, PUT, DELETE
 */

// 3rd party modules
var fs          = require('fs')
var express     = require('express')
var bodyparser  = require('body-parser')

// Custom modules
var certapi     = require('./api/certificate.js')
var caapi       = require('./api/ca.js')
var authapi     = require('./api/auth.js')
const path = require('path');


var apipath = '/api/v1';

/**
 * Initializes API paths.
 */
var initAPI = function(app) {
    app.post(apipath + '/certificate/request/', function(req, res) {
        certapi.certificate.request(req, res);
    });

    app.post(apipath + '/certificate/revoke/', function(req, res) {
        certapi.certificate.revoke(req, res);
    });

    app.post(apipath + '/ca/cert/get/', function(req, res) {
        caapi.cert.get(req, res);
    });

    app.post(apipath + '/certificates/list/', function(req, res) {
        certapi.certificates.list(req, res);
    });

    app.post(apipath + '/certificate/get/', function(req, res) {
        certapi.certificate.get(req, res);
    });

    app.post(apipath + '/auth/check/', function(req, res) {
        authapi.auth.check(req, res);
    });
    app.get('/LazzateCA1/emisorCA1.crl', function(req, res) {
         res.download(path.join(__dirname, '/data/mypki/intermediate/crl/crl.pem'), 'emisorCA1.crl', err => err && (console.error('Error al descargar el archivo:', err), res.status(500).send('Error al descargar el archivo')))
    });
    app.get('/crl/emisorCA1.crl', function(req, res) {
         res.download(path.join(__dirname, '/data/mypki/intermediate/crl/crl.pem'), 'emisorCA1.crl', err => err && (console.error('Error al descargar el archivo:', err), res.status(500).send('Error al descargar el archivo')))
    });
};



// Export initAPI() function (called by server.js)
module.exports = {
    initAPI: initAPI
}
