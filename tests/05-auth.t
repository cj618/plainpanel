use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use lib 'lib';
use PlainPanel::Config;
use PlainPanel::Auth;

my $dir = tempdir(CLEANUP => 1);
my $passwd = "$dir/passwd";
open my $fh, '>', $passwd or die $!;
print $fh PlainPanel::Auth->make_password_line('admin', 'secret');
close $fh;
my $cfg = bless { password_file => $passwd, session_secret => '012345678901234567890123456789' }, 'PlainPanel::Config';
my $auth = PlainPanel::Auth->new($cfg);
ok $auth->verify_password('admin', 'secret'), 'password verifies';
ok !$auth->verify_password('admin', 'wrong'), 'wrong password rejected';
my $cookie = $auth->make_session_cookie('admin');
is $auth->user_from_cookie($cookie), 'admin', 'session cookie verifies';

done_testing;
