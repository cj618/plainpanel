use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use lib 'lib';
use PlainPanel::Config;

my $dir = tempdir(CLEANUP => 1);
my $log = "$dir/messages";
open my $lfh, '>', $log or die $!;
print $lfh "hello\n";
close $lfh;

my $conf = "$dir/plainpanel.conf";
open my $cfh, '>', $conf or die $!;
print $cfh "session_secret = 012345678901234567890123456789\n";
print $cfh "password_file = $dir/passwd\n";
print $cfh "log_file = Test Log:$log\n";
close $cfh;

my $cfg = PlainPanel::Config->load($conf);
is scalar($cfg->log_files), 1, 'one log configured';
ok $cfg->allowed_log_path($log), 'configured log allowed';
ok !$cfg->allowed_log_path('/etc/passwd'), 'unconfigured absolute path rejected';
ok !$cfg->allowed_log_path('../../etc/passwd'), 'relative traversal rejected';

done_testing;
