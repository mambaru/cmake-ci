.PHONY: tests

GOAL ?= paranoid-tests

tests:
	./tests/test-hierarchy.sh $(GOAL)
