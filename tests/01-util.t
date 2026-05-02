use strict;
use warnings;
use Test::More;
use lib 'lib';
use PlainPanel::Util qw(h valid_positive_int sign_value verify_signed_value);

is h('<b>&"\''), '&lt;b&gt;&amp;&quot;&#39;', 'HTML escaping covers dangerous chars';
is valid_positive_int('10', 1, 20), 10, 'valid integer accepted';
is valid_positive_int('999', 1, 20), 20, 'integer capped';
is valid_positive_int('../x', 5, 20), 5, 'invalid integer rejected';

my $signed = sign_value('admin:123', '012345678901234567890123456789');
is verify_signed_value($signed, '012345678901234567890123456789'), 'admin:123', 'signed value verifies';
ok !defined verify_signed_value($signed . 'x', '012345678901234567890123456789'), 'tampered value fails';

done_testing;
