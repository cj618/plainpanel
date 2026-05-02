use strict;
use warnings;
use Test::More;
use lib 'lib';
use PlainPanel::Config;
use PlainPanel::System;

my $cfg = bless { allow_services => 0, allow_cron => 0 }, 'PlainPanel::Config';
my $sys = PlainPanel::System->new($cfg);
my ($code, $out) = $sys->capture_cmd($^X, '-e', 'print "ok"');
is $code, 0, 'command wrapper returns success';
is $out, 'ok', 'command wrapper captures output';
like $sys->services, qr/disabled/, 'services disabled safely';
like $sys->crontab, qr/disabled/, 'cron disabled safely';

done_testing;
