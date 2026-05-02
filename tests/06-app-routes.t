use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use lib 'lib';
use PlainPanel::Config;
use PlainPanel::Auth;
use PlainPanel::App;

my $dir = tempdir(CLEANUP => 1);
my $log = "$dir/messages";
open my $lfh, '>', $log or die $!;
print $lfh "one\ntwo error\nthree\n";
close $lfh;

my $passwd = "$dir/passwd";
open my $pfh, '>', $passwd or die $!;
print $pfh PlainPanel::Auth->make_password_line('admin', 'secret');
close $pfh;

my $conf = "$dir/plainpanel.conf";
open my $cfh, '>', $conf or die $!;
print $cfh "session_secret = 012345678901234567890123456789\n";
print $cfh "password_file = $passwd\n";
print $cfh "allow_cron = no\nallow_services = no\n";
print $cfh "log_file = Test:$log\n";
close $cfh;

local %ENV = (%ENV, REQUEST_METHOD => 'GET', QUERY_STRING => 'route=logs&path=' . $log . '&filter=error');
my $cfg = PlainPanel::Config->load($conf);
my $app = PlainPanel::App->new(config => $cfg);
my $html = $app->_logs;
like $html, qr/two error/, 'log route includes matching line';
unlike $html, qr/one\nthree/, 'filter excludes non-matching combined text';

$ENV{QUERY_STRING} = 'route=services';
$app = PlainPanel::App->new(config => $cfg);
like $app->_services, qr/disabled/, 'services route renders disabled state';

done_testing;
