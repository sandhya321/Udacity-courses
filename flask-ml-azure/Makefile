PYTHON ?= python3

setup:
	$(PYTHON) -m venv .venv

install:
	$(PYTHON) -m pip install --upgrade pip
	$(PYTHON) -m pip install -r requirements.txt

test:
	$(PYTHON) -m pytest -q


lint:
	$(PYTHON) -m pylint --disable=R,C,W1203 app.py

all: install lint test
