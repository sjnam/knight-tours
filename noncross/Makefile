MPTOPDF ?= mptopdf

.PHONY: noncross-1.pdf png clean

# The figures have no TeX labels, so mptopdf does the whole job: it calls mpost
# and converts the resulting figures (noncross.1 ...) to PDF (noncross-1.pdf ...).
noncross-1.pdf: noncross.mp ../celtic/ktknot.mp
	rm -f noncross.[0-9]*
	$(MPTOPDF) noncross.mp

# Bake figure 1, which imitates the photo KTc.jpg, into a PNG for the web.
# The figure uses only grays, so 8-bit grayscale is plenty; without -alpha remove
# the background comes out transparent. The PNG is the README's showcase and is
# kept in the repository, so its name must not match noncross-[0-9]*, which clean
# removes.
png: noncross.png
noncross.png: noncross-1.pdf
	magick -density 300 noncross-1.pdf -background black -alpha remove \
	  -colorspace Gray -depth 8 -strip $@

clean:
	rm -f noncross-[0-9]* noncross.[0-9]* noncross.log
