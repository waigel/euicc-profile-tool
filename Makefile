ASN1C     ?= asn1c
ASN1C_DIR := asn1c
SKELETONS := $(ASN1C_DIR)/skeletons
PKIX_DIR  := $(ASN1C_DIR)/examples
DIST      := dist
TOOL      := ept

PKIX_SOURCES := \
	$(PKIX_DIR)/rfc3280-PKIX1Explicit88.asn1 \
	$(PKIX_DIR)/rfc3280-PKIX1Implicit88.asn1

PROFILE_ASN  ?= profile-3.4.1.asn
ASN1_SOURCES := $(PROFILE_ASN) $(PKIX_SOURCES)

.PHONY: all dist test clean distclean

all: $(TOOL)

# For every profile in testdata/: check ASN.1 constraints, then round-trip
# DER -> XER -> DER and require byte-identity with the original.
test: $(TOOL)
	@status=0; tmp=$$(mktemp -d); \
	for f in testdata/*.der; do \
		if ! ./$(TOOL) -iber -onull -c "$$f" >/dev/null 2>&1; then \
			echo "FAIL constraints: $$f"; status=1; continue; \
		fi; \
		./$(TOOL) -iber -oxer "$$f" > "$$tmp/rt.xml" 2>/dev/null && \
		./$(TOOL) -ixer -oder "$$tmp/rt.xml" > "$$tmp/rt.der" 2>/dev/null && \
		cmp -s "$$f" "$$tmp/rt.der" \
			&& echo "PASS $$f" \
			|| { echo "FAIL round-trip: $$f"; status=1; }; \
	done; \
	rm -rf "$$tmp"; exit $$status

# The PKIX modules are not shipped in the asn1c repo; they are extracted
# from the RFC text by the bundled script.
$(PKIX_SOURCES): $(PKIX_DIR)/rfc3280.txt
	cd $(PKIX_DIR) && perl crfc2asn1.pl rfc3280.txt

dist: $(DIST)/converter-example.c

# asn1c-vn adds ASN.1 value notation output (-ovn/-ovnc/-ovna). It is an addon
# depending only on asn1c's runtime ABI; see $(VN_DIR)/contrib/README.md.
# Vendored as a submodule, like asn1c itself.
VN_DIR   := asn1c-vn
VN_PATCH := $(VN_DIR)/contrib/ept-vn.patch

# The patch is applied right after generation, because -D $(DIST) rewrites
# converter-example.c every time. -N keeps patch from prompting; if asn1c's
# example ever changes enough that the hunks stop applying, the build fails
# rather than silently dropping value notation support.
#
# -fwide-types generates INTEGER_t instead of "long" for an unconstrained
# INTEGER. euicc-rsp needs it: a certificate serial number may run to
# twenty octets (RFC 5280 section 4.1.2.2) and real eUICC certificates use
# more than the eight a long holds, so without it their own certificates
# do not decode. This module has to carry the same flag rather than merely
# tolerate it -- euicc-tools compiles one copy of the code both dists
# generate and checks them against each other on every build
# (tools/check-codec-agreement), which a flag set on one side only fails.
$(DIST)/converter-example.c: $(ASN1_SOURCES) $(VN_PATCH)
	mkdir -p $(DIST)
	$(ASN1C) -S $(SKELETONS) -pdu=auto -fcompound-names -fwide-types -D $(DIST) $(ASN1_SOURCES)
	patch -p1 -N -d $(DIST) < $(VN_PATCH)

# ASN_PDU_COLLECTION: generated with -pdu=auto, so every PDU type is
# selectable at runtime via `profile-tool -p <TypeName>`.
# PDU=ProfileElement: the default type when no -p is given.
# -idirafter (not -I.): PKIX generates Time.h, which would shadow the
# system <time.h> on macOS's case-insensitive filesystem.
# -I$(SKELETONS): asn1c copies only the skeletons this schema uses, so dist/
# lacks some headers (RELATIVE-OID.h for one) that asn1c-vn needs.
$(TOOL): $(DIST)/converter-example.c
	cd $(DIST) && cc -D_DARWIN_C_SOURCE -DASN_PDU_COLLECTION -DPDU=ProfileElement \
		-I$(abspath $(VN_DIR))/include -I$(abspath $(SKELETONS)) -idirafter . \
		$$(ls *.c | grep -v '^converter-example\.c$$') converter-example.c \
		$(abspath $(VN_DIR))/src/*.c \
		-o ../$(TOOL) -lm

clean:
	rm -f $(TOOL)

distclean: clean
	rm -rf $(DIST)
