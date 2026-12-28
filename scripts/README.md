# Local packaging and validation examples

[Back to project](../README.md)

The three files in examples/site are only a small test fixture, **not the actual RichardMajek.com source**. The scripts illustrate CI behavior without accessing any live service.

On an authorized Linux development machine with Bash, tar, GNU coreutils, Python 3 and Node.js:

```bash
(cd examples && sha256sum -c SHA256SUMS)
node --check examples/site/app.js
bash scripts/package.sh
```

The package script creates an archive and independent hash sidecar under dist/. The offline [validator](validate-package.py) verifies the expected hash, allows exactly three distinct nonempty regular-file members and rejects unexpected members, duplicates and non-regular entries. The example has demonstration size limits and does not extract files.

The [restricted staging transport](staging-transport.sh) is a sanitized client reference requiring explicit authorized configuration. It will not run without approved host, pinned known_hosts, SSH identity and build number. There is no included live server-side dispatcher or production promotion command.

These are examples, not exact original scripts. The live project validated source and artifact hashes with the same general logic. The historical dispatcher must be privately reviewed before authorized reuse; these examples do not replace its security checks.
