GTANGLE ?= gtangle
GWEAVE  ?= gweave
MPTOPDF ?= mptopdf

.PHONY: doc png clean

doc: frames.pdf

# frames.gw에서 Go 소스를 뽑는다.
frames.go: frames.gw
	$(GTANGLE) frames.gw

# 프로그램이 세 투어를 검증하고 겹친 액자를 그려 쓴다.
frames.mp: frames.go
	go run frames.go

# 겹친 액자 그림. 한 번에 둘이 함께 나온다---색으로 겹을 가른 것과 커누스의
# KTf.jpg처럼 벽에 걸린 꼴.
#
# 그림 파일에 TeX 라벨이 없으니 mptopdf에 통째로 맡긴다. mptopdf가 mpost를 부르고,
# 나온 그림 파일(frames.1 ...)을 PDF(frames-1.pdf ...)로 바꾼다.
frames-1.pdf: frames.mp
	rm -f frames.[0-9]*
	$(MPTOPDF) frames.mp
frames-2.pdf: frames-1.pdf

# frames.gw에서 문서를 뽑는다.
frames.tex: frames.gw
	$(GWEAVE) frames.gw

# 문서는 모든 페이지에 decoframe.pdf를, 뒤쪽 두 절에 액자 그림 둘을 쓴다.
frames.pdf: frames.tex frames-1.pdf frames-2.pdf decoframe.pdf
	luatex frames.tex

# 벽에 걸린 꼴(2번)을 README가 싣는 대표 그림으로 굽는다. 회색만 쓰는 그림이라 흑백
# 8비트면 넉넉하고, -alpha remove가 없으면 배경이 뚫린 채로 나온다.
png: frames.png
frames.png: frames-2.pdf
	magick -density 300 frames-2.pdf -background black -alpha remove \
	  -colorspace Gray -depth 8 -strip $@

clean:
	rm -f frames-[0-9].pdf frames.[0-9] frames.go frames.log frames.mp \
	      frames.pdf frames.tex frames.toc
