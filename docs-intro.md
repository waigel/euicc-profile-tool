An eUICC is a SIM that is soldered into a device. A mobile network operator
cannot exchange it. The operator loads a profile onto it instead.

A profile holds the file system, the keys, and the applications of one
subscription. A profile package is the file that carries a profile from the
operator to the eUICC.

The Trusted Connectivity Alliance defines the format of that file in *eUICC
Profile Package: Interoperable Format*, which the industry calls SAIP. These
pages describe version 3.4.1.

## Why the pages exist

An ASN.1 module gives the structure of a profile package. The module states
which elements exist, what type each element has, and how large each value can
be.

The module cannot state the rest. "A package holds exactly one header, and the
header comes first" is a sentence in the specification and not in the schema.
Those sentences are the rules on these pages.

A profile package that satisfies the schema can still fail on an eUICC. It can
put the PIN codes in the wrong context, or address an RFM instance that no
security domain owns. The rules catch that class of error.

## Who the pages are for

If you write a profile package, read these pages. If you read a package that
failed a check, read them too.

Each rule cites the clause of the specification that it comes from. A
disagreement about a rule is therefore a disagreement about a clause.

The specification itself is not reproduced here. The Trusted Connectivity
Alliance publishes it at
[trustedconnectivityalliance.org](https://trustedconnectivityalliance.org).
