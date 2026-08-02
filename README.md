# euicc-profile-tool

`ept` reads, converts and checks **eUICC profile packages**. The format is the
Trusted Connectivity Alliance's *eUICC Profile Package: Interoperable Format*,
version 3.4.1, which the industry calls SAIP.

The tool converts a profile package between DER, BER, unaligned PER, XER and a
text form that a person can read. Use it to see what a profile holds. Use it to
find an error in a profile generator. Use it to edit a profile as XML and to
encode the result again.

asn1c generates the C codec from [`profile-3.4.1.asn`](profile-3.4.1.asn), module
`PEDefinitions`. asn1c is a submodule of this repository.

## Documentation

**[eUICC Profile Reference](https://waigel.github.io/euicc-profile-tool/)**

The reference gives one page for each element of the format. A page holds the
type of the element, its size limit, its position in the tree, and the rules
that constrain it.

The reference is generated. The elements and the types come from the ASN.1
module in this repository. The rules come from
[saip-validator](https://github.com/waigel/saip-validator).
[asn1-docs](https://github.com/waigel/asn1-docs) joins the two.

## Requirements

You need a C compiler, `make` and `perl`. You also need `asn1c`. Install it with
`brew install asn1c`, or build it from the `asn1c/` submodule.

## Build

```sh
git clone --recurse-submodules https://github.com/waigel/euicc-profile-tool.git
cd euicc-profile-tool
make
```

The build has two steps. You can run each one alone:

- `make dist` writes the codec into `dist/` with asn1c. `PEDefinitions` imports
  the PKIX modules, and the asn1c repository does not ship them, so the build
  extracts `Certificate` from `asn1c/examples/rfc3280.txt`.
- `make` compiles that code together with the converter into `./ept`.

To remove the binary and `dist/`, run `make distclean`.

## Use

A profile package is a sequence of `ProfileElement` values, and that is the
default type. The examples use the sample profiles in [`testdata/`](testdata/).

Read a DER profile package as text:

```sh
./ept -iber -otext "testdata/TS48 V7.0 eSIM_GTP_SAIP2.3_NoBERTLV.der"
```

Convert DER to XER, and back after an edit:

```sh
./ept -iber -oxer "testdata/TS48 V7.0 eSIM_GTP_SAIP2.3_NoBERTLV.der" > profile.xml
./ept -ixer -oder profile.xml > profile.der
```

Make sure that a profile obeys the ASN.1 constraints, without output:

```sh
./ept -iber -onull -c profile.der
```

Read another type. For the list of types, run `-p list`:

```sh
./ept -p UICCCapability -iber -otext capability.der
```

For every option, run `./ept -h`.

## Tests

```sh
make test
```

For each profile in `testdata/`, the test does two things. It checks the ASN.1
constraints. Then it converts the profile from DER to XER and back, and compares
the result against the original byte for byte.

The test profiles are the [GSMA TS.48 Generic eUICC Test
Profiles](https://github.com/GSMATerminals/Generic-eUICC-Test-Profile-for-Device-Testing-Public),
version 7.0, SAIP 2.3. The `*.txt` files beside them are GSMA's own decodings in
ASN.1 value notation.

## Notes

The build uses `-idirafter` and not `-I.`. The PKIX module produces a `Time.h`.
On a case-insensitive filesystem, that header hides the system `<time.h>`.

To build against another revision of the specification, run
`make PROFILE_ASN=profile-x.y.z.asn`.

## Licence and attribution

The code of this project, its Makefile and its documentation are under the [MIT
License](LICENSE). Three parts have their own terms:

- The `PEDefinitions` module ([`profile-3.4.1.asn`](profile-3.4.1.asn)) is
  © [Trusted Connectivity Alliance](https://trustedconnectivityalliance.org/)
  ltd. It comes from the public specification and is not under an open source
  licence. Its copyright notice states:

  > the information contained in this document may be used, disclosed and
  > reproduced without the prior written authorization of Trusted Connectivity
  > Alliance

  The specification carries no warranty. Read its IPR disclaimer.
- The profiles in [`testdata/`](testdata/), both the `*.der` files and the
  `*.txt` decodings, are © GSMA. They come from the [TS.48
  repository](https://github.com/GSMATerminals/Generic-eUICC-Test-Profile-for-Device-Testing-Public)
  under the [Apache License
  2.0](https://github.com/GSMATerminals/Generic-eUICC-Test-Profile-for-Device-Testing-Public/blob/master/LICENSE).
- The code generator and the runtime skeletons are
  [asn1c](https://github.com/vlm/asn1c) by Lev Walkin, under a BSD licence.
