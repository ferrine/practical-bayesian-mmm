# Build every lecture deck to a PDF beside its source:
#   bayes/lectures/aNN/aNN.typ, mmm/lectures/bNN/bNN.typ -> .pdf
#
#   nix-shell --run make          # all decks
#   nix-shell --run 'make -j'     # in parallel
#   nix-shell --run 'make data'   # regenerate figure data (lectures/*/make_data.py -> data.json)
#   make clean

TYPST ?= typst
PYTHON ?= python3

DECKS := $(wildcard bayes/lectures/a[0-9][0-9]/a[0-9][0-9].typ mmm/lectures/b[0-9][0-9]/b[0-9][0-9].typ)
PDFS := $(DECKS:.typ=.pdf)
DATA := $(patsubst %/make_data.py,%/data.json,$(wildcard */lectures/*/make_data.py))

.PHONY: all data clean
all: $(PDFS)
data: $(DATA)

# A deck depends on everything in its own folder and on the shared theme.
.SECONDEXPANSION:
%.pdf: %.typ $$(wildcard $$(dir $$*)*.typ $$(dir $$*)*.json) lib/style.typ
	$(TYPST) compile --root . $< $@

%/data.json: %/make_data.py
	$(PYTHON) $<

clean:
	rm -f $(PDFS)
