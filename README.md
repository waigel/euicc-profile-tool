# euicc-profile-tool

`ept` decodes, inspects and converts **eUICC profile packages** as defined by the
Trusted Connectivity Alliance's *eUICC Profile Package: Interoperable Format
Technical Specification* (SAIP), version 3.4.1.

It converts profile packages between DER/BER, unaligned PER, XER (XML) and a
human-readable text form — useful for inspecting what a profile actually
contains, debugging profile generation, or hand-editing a profile as XML and
re-encoding it.

The C codec is generated from the ASN.1 definitions
([`profile-3.4.1.asn`](profile-3.4.1.asn), module `PEDefinitions`) with
[asn1c](https://github.com/vlm/asn1c), which is included as a git submodule.

## Requirements

- `asn1c` on your `PATH` (e.g. `brew install asn1c`, or build it from the
  `asn1c/` submodule)
- a C compiler, `make` and `perl`

## Build

```sh
git clone --recurse-submodules https://github.com/waigel/euicc-profile-tool.git
cd euicc-profile-tool
make
```

This runs two steps, which you can also invoke separately:

- `make dist` — generates the ASN.1 codec into `dist/` using asn1c
  (`-pdu=auto -fcompound-names`, skeletons taken from the submodule). The
  PKIX modules imported by `PEDefinitions` (`Certificate` from RFC 5280) are
  not shipped in the asn1c repo; they are extracted from
  `asn1c/examples/rfc3280.txt` automatically.
- `make` — compiles the generated code plus the converter into `./ept`.

`make distclean` removes the binary and the generated `dist/` folder.

## Usage

A profile package is a sequence of `ProfileElement` PDUs, which is the
default type. Common invocations (sample profiles live in
[`testdata/`](testdata/)):

```sh
# Dump a DER-encoded profile package as human-readable text
./ept -iber -otext "testdata/TS48 V7.0 eSIM_GTP_SAIP2.3_NoBERTLV.der"

# Convert DER -> XER (XML), edit, and encode back
./ept -iber -oxer "testdata/TS48 V7.0 eSIM_GTP_SAIP2.3_NoBERTLV.der" > profile.xml
./ept -ixer -oder profile.xml > profile.der

# Validate a profile against the ASN.1 constraints without output
./ept -iber -onull -c profile.der

# Decode a different PDU type (see `-p list` for all available types)
./ept -p UICCCapability -iber -otext capability.der
```

Run `./ept -h` for the full option list.

## Tests

```sh
make test
```

For every profile in `testdata/` this checks the ASN.1 constraints and
round-trips it DER → XER → DER, requiring the re-encoded output to be
byte-identical to the original. The test profiles are the [GSMA TS.48
Generic eUICC Test Profiles](https://github.com/GSMATerminals/Generic-eUICC-Test-Profile-for-Device-Testing-Public)
(v7.0, SAIP 2.3), together with GSMA's reference decodings in ASN.1 value
notation (`*.txt`).

## Notes

- The build uses `-idirafter` instead of `-I.` because the PKIX module
  generates a `Time.h`, which would shadow the system `<time.h>` on
  case-insensitive filesystems (macOS).
- Build against a different spec revision with
  `make PROFILE_ASN=profile-x.y.z.asn`.

## License & attribution

This project's own code (Makefile, tooling, documentation) is licensed under
the [MIT License](LICENSE). Third-party content is licensed separately:

- The `PEDefinitions` ASN.1 module ([`profile-3.4.1.asn`](profile-3.4.1.asn))
  is © [Trusted Connectivity
  Alliance](https://trustedconnectivityalliance.org/) ltd., taken from the
  public *eUICC Profile Package: Interoperable Format Technical Specification*
  v3.4.1. It is not under an OSS license; per the specification's copyright
  notice, "the information contained in this document may be used, disclosed
  and reproduced without the prior written authorization of Trusted
  Connectivity Alliance" (no warranty, see the IPR disclaimer in the
  specification).
- The test profiles in [`testdata/`](testdata/) (`*.der` and the `*.txt`
  reference decodings) are taken from the [GSMA Generic eUICC Test Profile
  for Device Testing
  (TS.48)](https://github.com/GSMATerminals/Generic-eUICC-Test-Profile-for-Device-Testing-Public)
  repository, © GSMA, licensed under the [Apache License
  2.0](https://github.com/GSMATerminals/Generic-eUICC-Test-Profile-for-Device-Testing-Public/blob/master/LICENSE).
- ASN.1 code generation and runtime skeletons by
  [asn1c](https://github.com/vlm/asn1c) (Lev Walkin), BSD-licensed.
