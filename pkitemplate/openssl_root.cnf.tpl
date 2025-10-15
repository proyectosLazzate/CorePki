[ ca ]
default_ca = {defaultCARoot}

[ {defaultCARoot} ]
dir               = {basedir}
certs             = $dir/certs
crl_dir           = $dir/crl
new_certs_dir     = $certs
database          = $dir/index.db
serial            = $dir/serial
RANDFILE          = $dir/.rand
private_key       = $dir/myRoot.key
certificate       = $dir/Lazzate_Root_CA1.cer
crlnumber         = $dir/crlnumber
crl               = $dir/crl/root.crl
crl_extensions    = crl_ext
default_crl_days  = 7
default_md        = sha256
name_opt          = ca_default
cert_opt          = ca_default
default_days      = {days}
preserve          = no
policy            = policy_any
email_in_dn       = no
rand_serial       = no

[ policy_any ]
countryName             = supplied
stateOrProvinceName     = optional
organizationName        = match
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
default_bits = 2048
distinguished_name = req_distinguished_name
string_mask = utf8only
default_md = sha256
x509_extensions   = v3_ca

[ req_distinguished_name ]
countryName={country}
stateOrProvinceName={state}
localityName={locality}
0.organizationName={organization}
organizationalUnitName = {organizationalUnitName}
commonName={commonname}
#emailAddress = {emailAddress}
description = {description}
countryName_default             = {country}
stateOrProvinceName_default     = {state}
localityName_default            = {locality}
0.organizationName_default      = {organization}
organizationalUnitName_default  = {organizationalUnitName}
commonName_default={commonname}
emailAddress_default            = {emailAddress}

[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
basicConstraints = critical, CA:true, pathlen:2
crlDistributionPoints = URI:{crlurl}
certificatePolicies = @cert_policies

[cert_policies]
policyIdentifier = 1.3.6.1.4.1.59382.1
CPS.1            = "https://enext.ec/descargas/politicas/certificados.pdf"
userNotice.1 = @notice

[notice]
explicitText = {notice1}

[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
crlDistributionPoints = URI:{crlurlIntermediate}
authorityInfoAccess = OCSP;URI:{authorityInfoAccessIntermadiate}
#authorityInfoAccess_1 = caIssuers;URI:{authorityInfoAccessIntermadiate1}
