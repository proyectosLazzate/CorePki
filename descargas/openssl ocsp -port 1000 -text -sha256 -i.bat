openssl ocsp -port 1000 -text -sha256 -index index.db -CA ca-chain.crt -rkey ocsp/ocsp.key.pem -rsigner ocsp/ocsp.crt

openssl ocsp -index index.db -port 8777 -rsigner ocsp/ocsp.crt -rkey ocsp/ocsp.key -CA ca-chain.crt


openssl ca -config openssl.cnf -gencrl -out crl/crl.pem