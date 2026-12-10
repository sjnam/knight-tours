GTANGLE ?= gtangle
GWEAVE  ?= gweave
MPOST   ?= mpost

.PHONY: doc png clean

doc: frame.pdf

# Extract the Go source from frame.gw.
frame.go: frame.gw
	$(GTANGLE) frame.gw

# The program builds and writes the frame macros.
framedef.mp: frame.go
	go run frame.go

# All seven figures in the document come from frame.mp. frame.mp is written by
# hand; only the frame itself (frame-1.pdf) calls the macros in framedef.mp.
# frame-2..7.pdf come out along with it.
#
# The btex labels are typeset with plain TeX. Since mptopdf always runs with
# --tex=latex, we call mpost ourselves and use mptopdf only to convert the
# resulting figures (frame.1 ...) to PDF.
frame-1.pdf: frame.mp framedef.mp
	rm -f frame.[0-9]*
	$(MPOST) --tex=etex frame.mp && mptopdf frame.[0-9]*

# Extract the document from frame.gw.
frame.tex: frame.gw
	$(GWEAVE) frame.gw

# The document puts frame-1.pdf on every page and frame-2..7.pdf in the text.
frame.pdf: frame.tex frame-1.pdf
	luatex frame.tex

# The README's showcase is baked from a landscape frame (73x103). The document
# uses a portrait frame as its page background, so to avoid overwriting
# framedef.mp we build this one separately in png.tmp and remove it afterwards.
# The figure is black lines on white paper, so we fill the background with
# white---left transparent, the lines vanish into a dark screen.
png: deco-frame.png
deco-frame.png: frame.go
	rm -rf png.tmp && mkdir png.tmp
	cd png.tmp && go run ../frame.go 73 103 && \
	  $(MPOST) --tex=etex -jobname=wide \
	    '\relax input framedef; beginfig(1); frame(black, white, 0.2pt); endfig; end.' && \
	  mptopdf wide.1
	magick -density 300 png.tmp/wide-1.pdf -background white -alpha remove \
	  -colorspace Gray -depth 8 -strip $@
	rm -rf png.tmp

clean:
	rm -rf frame-[0-9].pdf frame.[0-9] frame.go frame.log frame.mpx \
	      framedef.mp frame.pdf frame.tex frame.toc png.tmp
