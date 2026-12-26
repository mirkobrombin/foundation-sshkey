# sshkey

The keys of SSH for Foundation programs: the files of OpenSSH, fingerprints, known servers and signatures.

- `ParsePrivate` reads private keys of OpenSSH and OpenSSL, with a password or without, and `WritePrivate` writes them.
- `ParsePublic` and `WritePublic` are for lines such as `ssh-ed25519 AAAA... ada@example`. `Fingerprint` gives the short
  form that people compare.
- `ParseHosts` reads `known_hosts`. `Check` tells whether a server is `Known`, `Unknown`, `Changed` or `Revoked`, and
  `HostLine` writes a new line, with a hidden name if you like.
- `ParseAllowed` reads `authorized_keys` with the options of each key.
- `SignFile` and `VerifyFile` make and check the signatures of `ssh-keygen -Y`, which git has for commits too.
- `Blob`, `FromBlob`, `Sign` and `Verify` work on what goes over the wire, and `Writer` and `Reader` on the values in it.

Keys are Ed25519, RSA, or ECDSA on the curves P-256, P-384 and P-521. They are those of
[pubkey](https://github.com/mirkobrombin/foundation-pubkey), which makes new ones. RSA signs with SHA-2 only. Private
keys are locked with AES, in counter mode when written. A password takes a good part of a second, on purpose.

Certificates and keys that live in hardware are not known here. Lines with them are skipped.

## Use

```
dependency sshkey ^0.1.0 registry foundation
dependency octets ^0.1.5 registry foundation
dependency pubkey ^0.1.1 registry foundation
```

```foundation
import octets
import pubkey
import sshkey

// Makes a new key and returns its private and public file.
fn newKey(comment String, password String) Result<[2]String, sshkey.Error> {
    const key = pubkey.NewKey(.Ed25519) else reason {
        return .Err(.Damaged(reason = reason))
    }
    const private = sshkey.WritePrivate(key, comment, password) else reason {
        return .Err(reason)
    }
    const public = sshkey.WritePublic(key.Public(), comment) else reason {
        return .Err(reason)
    }
    .Ok([private, public + "\n"])
}

// Tells whether somebody of a list has signed a file.
fn isSigned(data octets.Octets, signature String, list String) bool {
    const signer = sshkey.VerifyFile(signature, "file", data) else {
        return false
    }
    var isListed = false
    sshkey.ParseAllowed(list).Each(fn(
        at usize,
        one sshkey.Allowed
    ) void capture(signer, &isListed) {
        isListed = isListed || one.Key.Equal(signer)
    })
    isListed
}
```

The keys, lists and signatures of the tests were made with OpenSSH 9.6, by `gen/main.sh`. In the other direction,
`ssh-keygen` was tried on what this package writes.

## License

MIT OR Apache-2.0.
