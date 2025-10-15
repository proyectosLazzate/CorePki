# NodePKI

_NodePKI is a simple NodeJS based PKI manager for small corporate environments._

---

## Implemented Features

- Auto-create a PKI with root CA and intermediate CA
- Request new certificates
- List available certificates
- Download issued certificate files
- Revoke issued certificate
- OSCP server
- CRL HTTP server

## Requirements

- Linux OS
- NodeJS
- NPM
- OpenSSL

## Setup instructions

    git clone git clone https://github.com/DeployWe-go/PKICore.git
    cd nodepki
    npm install

### Configure NodePKI

There is an example config file "config.yml.default" which can be copied to "config.yml". Change config.yml to fit your environment. The passwords defined in config.yml will be used to create the PKI.

## Start all the things!

Start your API server:

    nodejs server.js

CA files in data/mypki will be created on first startup.

## API user login

### Add new user

    nodejs nodepkictl useradd --username user1 --password user1password

### Remove user

    nodejs nodepkictl userdel --username user1

## API usage

For information on how to use the API, read [API.md](/API.md)
