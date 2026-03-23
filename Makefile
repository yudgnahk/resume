.PHONY: all clean purge view text

LATEX_ENGINE=pdflatex
LATEX_ENGINE_OPTION=
TXT_EXTRACT=pdftotext -raw
VIEW=evince
SRC=src
OUT=out

# Font configurations: name|package-line|optional-extra-line
FONTS=lmodern|\\usepackage{lmodern}| \
      helvetica|\\usepackage[scaled]{helvet}|\\renewcommand\\familydefault{\\sfdefault} \
      times|\\usepackage{mathptmx}| \
      charter|\\usepackage{charter}|

FONT_TARGETS=$(foreach font,$(FONTS),$(OUT)/long-$(firstword $(subst |, ,$(font))).pdf)
TARGETS=$(OUT)/long.pdf $(OUT)/short.pdf $(FONT_TARGETS)
TXTS=$(OUT)/long.txt $(OUT)/short.txt

all: $(TARGETS)

txt: $(TXTS)

clean:
	rm $(TARGETS)

purge:
	rm $(OUT)/*
	rmdir $(OUT)

view:
	$(VIEW) $(OUT)/*.pdf&

$(OUT):
	mkdir $@

# Generate font-variant PDFs by injecting font packages after \usepackage[T1]{fontenc}
$(OUT)/long-%.pdf: $(SRC)/long.tex | $(OUT)
	$(eval FONT_CONFIG=$(filter $*|%,$(FONTS)))
	$(eval FONT_PKG=$(word 2,$(subst |, ,$(FONT_CONFIG))))
	$(eval FONT_EXTRA=$(word 3,$(subst |, ,$(FONT_CONFIG))))
	@if [ -z "$(FONT_PKG)" ]; then echo "Unknown font: $*"; exit 1; fi
	@awk '/\\usepackage\[T1\]\{fontenc\}/ { print; print "$(FONT_PKG)"; $(if $(FONT_EXTRA),print "$(FONT_EXTRA)";) next } {print}' \
	    $(SRC)/long.tex > $(OUT)/long-$*.tex
	TEXINPUTS=$$TEXINPUTS:$(SRC) $(LATEX_ENGINE) $(LATEX_ENGINE_OPTION) -output-directory=$(OUT) $(OUT)/long-$*.tex

$(OUT)/%.pdf: $(SRC)/%.tex | $(OUT)
	TEXINPUTS=$$TEXINPUTS:$(SRC) $(LATEX_ENGINE) $(LATEX_ENGINE_OPTION) -output-directory=$(OUT) $<

$(OUT)/%.txt: $(OUT)/%.pdf
	$(TXT_EXTRACT) $<
