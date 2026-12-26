#!/bin/sh
# Makes the keys, signatures and lists of testdata with OpenSSH. Nobody uses
# these keys for anything else. The password is always "open sesame".
set -e
cd "$(dirname "$0")/../testdata"
rm -f ./*
printf 'some data\n' > data
while read -r name kind bits; do
    ssh-keygen -q -t "$kind" -b "$bits" -N "" -C "$name of the tests" -f "$name"
    cp "$name" "$name.locked"
    ssh-keygen -q -p -P "" -N "open sesame" -a 4 -f "$name.locked" > /dev/null
    ssh-keygen -q -Y sign -n file -f "$name" < data > "$name.sig" 2> /dev/null
    ssh-keygen -l -f "$name.pub" >> fingerprints
    printf '%s.example,10.0.0.* ' "$name" >> known_hosts
    cut -d ' ' -f 1,2 "$name.pub" >> known_hosts
    printf '[%s.example]:2222 ' "$name" >> hidden
    cut -d ' ' -f 1,2 "$name.pub" >> hidden
done <<END
ed25519 ed25519 256
p256 ecdsa 256
p384 ecdsa 384
p521 ecdsa 521
rsa rsa 2048
END
ssh-keygen -q -H -f hidden
rm hidden.old
for cipher in aes128-ctr aes256-cbc aes256-gcm@openssh.com; do
    ssh-keygen -q -t ed25519 -N "open sesame" -a 2 -Z "$cipher" -C "$cipher" \
        -f "${cipher%@*}"
    rm "${cipher%@*}.pub"
done
ssh-keygen -q -t rsa -b 2048 -m PEM -N "" -C "" -f pem
chmod 644 ./*
