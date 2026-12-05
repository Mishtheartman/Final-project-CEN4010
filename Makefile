.PHONY: test demo clean
PY ?= python3

test:
	$(PY) -m unittest discover -s tests -v

demo:
	$(PY) -m casta demo

clean:
	rm -rf output __pycache__ casta/__pycache__ tests/__pycache__
