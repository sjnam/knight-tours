GTANGLE ?= gtangle
GWEAVE  ?= gweave
MPTOPDF ?= mptopdf

.PHONY: doc png wall clean

doc: frames.pdf

# Extract the Go source from frames.gw.
frames.go: frames.gw
	$(GTANGLE) frames.gw

# The program verifies the three tours and writes the overlaid frames.
frames.mp: frames.go
	go run frames.go

# The overlaid frames. Two figures come out at once---one that tells the layers
# apart by color, and one hung on the wall like Knuth's KTf.jpg.
#
# The figures have no TeX labels, so mptopdf does the whole job: it calls mpost
# and converts the resulting figures (frames.1 ...) to PDF (frames-1.pdf ...).
frames-1.pdf: frames.mp
	rm -f frames.[0-9]*
	$(MPTOPDF) frames.mp
frames-2.pdf: frames-1.pdf

# Extract the document from frames.gw.
frames.tex: frames.gw
	$(GWEAVE) frames.gw

# The document puts decoframe.pdf on every page and the two frame figures in its
# last two sections.
frames.pdf: frames.tex frames-1.pdf frames-2.pdf decoframe.pdf
	luatex frames.tex

# Bake the wall-hung version (figure 2) into the README's showcase. The figure
# uses only grays, so 8-bit grayscale is plenty; without -alpha remove the
# background comes out transparent.
png: frames.png
frames.png: frames-2.pdf
	magick -density 300 frames-2.pdf -background black -alpha remove \
	  -colorspace Gray -depth 8 -strip $@

# The wall version again, in MetaPost alone: the tours come from
# ../deco-frame/knight-frame.mp instead of frames.go. The figure has no TeX
# labels, so mptopdf does the whole job.
wall: nested-wall-1.pdf
nested-wall-1.pdf: nested-wall.mp ../celtic/ktknot.mp ../deco-frame/knight-frame.mp
	rm -f nested-wall.[0-9]*
	$(MPTOPDF) nested-wall.mp

clean:
	rm -f frames-[0-9].pdf frames.[0-9] frames.go frames.log frames.mp \
	      frames.pdf frames.tex frames.toc \
	      nested-wall.[0-9]* nested-wall-[0-9]*.pdf nested-wall.log
