VERSION = `cat VERSION`
.PHONY: build run daemon test run-local black black-check update-requirements

build:
	docker build --tag opentopodata:$(VERSION) --file docker/Dockerfile .

build-m1:
	docker build --tag opentopodata:$(VERSION) --file docker/apple-silicon.Dockerfile .

rebuild:
	docker build --no-cache --tag opentopodata:$(VERSION) --file docker/Dockerfile .

rebuild-m1:
	docker build --no-cache --tag opentopodata:$(VERSION) --file docker/apple-silicon.Dockerfile .

run:
	docker run --rm -it --volume "$(shell pwd)/data:/app/data:ro" -p 5000:5000 opentopodata:$(VERSION) 

daemon:
	docker run --rm -itd --volume "$(shell pwd)/data:/app/data:ro" -p 5000:5000 opentopodata:$(VERSION) 

test: build black-check 
	docker run --rm -e DISABLE_MEMCACHE=1 --volume "$(shell pwd)/htmlcov:/app/htmlcov" opentopodata:$(VERSION) python -m pytest --ignore=data --ignore=scripts --cov=opentopodata --cov-report html --timeout=10

test-m1: build-m1 black-check 
	docker run --rm -e DISABLE_MEMCACHE=1 --volume "$(shell pwd)/htmlcov:/app/htmlcov" opentopodata:$(VERSION) python -m pytest --ignore=data --ignore=scripts --cov=opentopodata --cov-report html --timeout=10

run-local:
	FLASK_APP=opentopodata/api.py FLASK_DEBUG=1 flask run --port 5000

black:
	black --target-version py313 tests opentopodata docker

black-check:
	docker run --rm opentopodata:$(VERSION) python -m black --check --target-version py313 tests opentopodata

update-requirements:
	# Hashed lockfile for the Python version in docker/Dockerfile. Run the
	# test suite afterwards (make test).
	uv pip compile requirements.in --python-version 3.13 --generate-hashes --upgrade -o requirements.txt

