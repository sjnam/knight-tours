MPTOPDF ?= mptopdf

.PHONY: frieze-1.pdf png clean

# The figures have no TeX labels, so mptopdf does the whole job: it calls mpost
# and converts the resulting figures (frieze.1 ...) to PDF (frieze-1.pdf ...).
frieze-1.pdf: frieze.mp ../celtic/ktknot.mp
	rm -f frieze.[0-9]*
	$(MPTOPDF) frieze.mp

# Bake figure 20, which imitates the whole photo KTb.jpg, into a PNG for the web.
# The figure uses only grays, so 8-bit grayscale is plenty; without -alpha remove
# the background comes out transparent. The PNG is the README's showcase and is
# kept in the repository, so its name must not match frieze-[0-9]*, which clean
# removes.
png: long-and-skinny.png
long-and-skinny.png: frieze-1.pdf
	magick -density 300 frieze-20.pdf -background black -alpha remove \
	  -colorspace Gray -depth 8 -strip $@

clean:
	rm -f frieze-[0-9]* frieze.[0-9]* frieze.log
