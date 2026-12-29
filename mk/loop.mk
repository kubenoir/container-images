# Runs a target in every directory of $(directories). A failure does not stop the others, but it is the result at the end.
targets := build test scan push clean_images

.PHONY: $(targets)
$(targets):
	@failed=""; \
	for directory in $(directories); do \
		$(MAKE) -C "$$directory" $@ || failed="$$failed $$directory"; \
	done; \
	if [ -n "$$failed" ]; then echo "[ERROR] $@ failed:$$failed" >&2; exit 1; fi
