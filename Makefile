.PHONY: test syntax dist

test:
	prove -l tests

syntax:
	find cgi-bin lib tests -name '*.pl' -o -name '*.pm' -o -name '*.cgi' -o -name '*.t' | xargs -n1 perl -Ilib -c

dist:
	git archive --format=tar.gz --prefix=plainpanel/ -o plainpanel.tar.gz HEAD
