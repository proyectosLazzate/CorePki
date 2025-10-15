
[ca]
default_ca = {defaultCAIntermediate}

[ {defaultCAIntermediate} ]

dir               = {basedir}
certs             = $dir/certs
crl_dir           = $dir/crl
new_certs_dir     = $certs
database          = $dir/index.db
serial            = $dir/serial
RANDFILE          = $dir/.rand
private_key       = $dir/myIssuing.key
certificate       = $dir/Emisor_CA.cer
crlnumber         = $dir/crlnumber
crl               = $dir/crl/intermediate.crl
crl_extensions    = crl_ext
default_crl_days  = 7
default_md        = sha256
name_opt          = ca_default
cert_opt          = ca_default
default_days      = {days}
preserve          = no
policy            = policy_any
#email_in_dn             = no                    # Add email to cert DN
#rand_serial             = no

#unique_subject    = no
# Copy SAN
#copy_extensions = copy
#x509_extensions         = signing_ca_ext             # Default cert extensions



[ policy_any ]
countryName             = supplied
organizationName        = match
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
default_bits            = 2048                  # RSA key size
distinguished_name      = req_distinguished_name                 # DN section
string_mask             = utf8only              # Emit UTF-8 strings
default_md              = sha256                  # MD to use
x509_extensions     = v3_ca
#encrypt_key             = yes                   # Protect private key
#utf8                    = yes                   # Input is UTF-8
#prompt                  = no                    # Don't prompt for DN
#req_extensions          = req_distinguished_name          # Desired extensions


[ req_distinguished_name ]
countryName ={country}
emailAddress = {emailAddress}
0.organizationName ={organization}
organizationalUnitName ={organizationalUnitName}
commonName ={commonname}
description = {description}

[ user_cert ]

basicConstraints = critical, CA:FALSE

subjectKeyIdentifier = hash

authorityKeyIdentifier = keyid,issuer

keyUsage = critical, nonRepudiation, digitalSignature, keyEncipherment

extendedKeyUsage = critical, nonRepudiation, digitalSignature, keyEncipherment

crlDistributionPoints = URI:{crlurlIntermediate}

certificatePolicies = @cert_policies

subjectAltName = @alt_name

authorityInfoAccess = caIssuers;URI:{authorityInfoAccessIntermadiate}




[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
basicConstraints = critical, CA:true, pathlen:2
crlDistributionPoints = URI:{crlurl}
authorityInfoAccess = caIssuers;URI:{authorityInfoAccessIntermadiate}
#certificatePolicies = @cert_policies







[cert_policies]
policyIdentifier = 1.3.6.1.4.1.59382.1
userNotice.1 = @notice
policyIdentifier = 1.3.6.1.4.1.59382.2
userNotice.2 = @notice2

[notice]
explicitText = "El presente certificado es emitido en base a las políticas de seguridad de Lazzate Cia. Ltda."

[notice2]
explicitText = "El presente certificado subordinado es emitido en base a las políticas de seguridad de Lazzate Cia. Ltda."


[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
crlDistributionPoints = URI:{crlurlIntermediate}
authorityInfoAccess = caIssuers;URI:{authorityInfoAccessIntermadiate}
#authorityInfoAccess_1 = caIssuers;URI:{authorityInfoAccessIntermadiate1}















[ match_pol ]
countryName                 = optional
stateOrProvinceName         = optional
localityName                = optional
organizationName            = supplied
organizationalUnitName      = optional
commonName               = supplied


[ any_pol ]
domainComponent         = optional
countryName             = optional
stateOrProvinceName     = optional
localityName            = optional
organizationName        = optional
organizationalUnitName  = optional
commonName              = optional
emailAddress            = optional 

[signing_ca_ext]
keyUsage                = critical, digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment, keyAgreement, keyCertSign, cRLSign
basicConstraints        = critical,CA:true,pathlen:0
subjectKeyIdentifier    = hash
authorityKeyIdentifier  = keyid:always

[ pdf_signing_ext ]
{customExtension}
basicConstraints = critical, CA:FALSE
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
keyUsage = critical, nonRepudiation, digitalSignature, keyEncipherment
crlDistributionPoints = URI:http:/enext1.xyz/LazzateCA1/emisorCA1.crl
certificatePolicies = @cert_policies
subjectAltName = @alt_names
authorityInfoAccess = OCSP;URI:http://enext1.xyz:8777/adss/ocsp

[alt_names]
{alternativeName}


### For server certificates
[ server_cert ]
basicConstraints = CA:FALSE
nsCertType = server
nsComment = "OpenSSL Generated Server Certificate"
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer:always
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
issuerAltName = issuer:copy
crlDistributionPoints = URI:{crlurl}
authorityInfoAccess = OCSP;URI:{ocspurl}


### For CRLs
[ crl_ext ]
authorityKeyIdentifier=keyid:always


### For OCSP certificates
[ ocsp ]
basicConstraints = CA:FALSE
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, OCSPSigning

