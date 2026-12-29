# Minimal makefile for Sphinx documentation
#

# You can set these variables from the command line.
SPHINXOPTS    =
SPHINXBUILD   = sphinx-build
SPHINXPROJ    = openmediavault-wiki
SOURCEDIR     = .
BUILDDIR      = _build
VENVDIR       = venv
PORT          = 8088

# Helper targets to create the isolated Python environment.
# E.g. `make PORT=8001 serve`
venv:
	@if ! $(VENVDIR)/bin/python3 -c "import sphinx_autobuild, rstcheck" 2>/dev/null || [ requirements.txt -nt $(VENVDIR) ]; then \
		rm -rf $(VENVDIR); \
		python3 -m venv $(VENVDIR); \
		. $(VENVDIR)/bin/activate; \
		pip install -r requirements.txt; \
		touch $(VENVDIR); \
	fi

buildvenv: venv

serve: venv
	( \
		. $(VENVDIR)/bin/activate; \
		sphinx-autobuild --port $(PORT) "$(SOURCEDIR)" "$(BUILDDIR)/html" \
	)

# Put it first so that "make" without argument is like "make help".
help:
	@$(SPHINXBUILD) -M help "$(SOURCEDIR)" "$(BUILDDIR)" $(SPHINXOPTS) $(O)

clean:
	rm -rf "$(BUILDDIR)"

cleanall: clean
	rm -rf "$(VENVDIR)"

lint: venv
	( \
		. $(VENVDIR)/bin/activate; \
		rstcheck --recursive *.rst ./administration ./development ./installation ./various \
	)

.PHONY: serve buildvenv clean cleanall help lint venv Makefile

# Catch-all target: route all unknown targets to Sphinx using the new
# "make mode" option.  $(O) is meant as a shortcut for $(SPHINXOPTS).
%: Makefile
	@$(SPHINXBUILD) -M $@ "$(SOURCEDIR)" "$(BUILDDIR)" $(SPHINXOPTS) $(O)
