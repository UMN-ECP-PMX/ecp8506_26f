.PHONY: all render docs clean

all: docs

render:
	quarto render slides.qmd

# Render and publish the self-contained deck for GitHub Pages
docs: render
	mkdir -p docs
	cp slides.html docs/index.html
	touch docs/.nojekyll

clean:
	rm -f slides.html slides.knit.md
