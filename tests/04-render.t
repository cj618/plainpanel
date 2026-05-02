use strict;
use warnings;
use Test::More;
use lib 'lib';
use PlainPanel::Render;

my $page = PlainPanel::Render::page(title => '<x>', body => '<p>ok</p>', user => 'admin');
like $page, qr/&lt;x&gt;/, 'title escaped';
like $page, qr/<p>ok<\/p>/, 'body inserted as trusted internal html';
like PlainPanel::Render::pre_block('<script>'), qr/&lt;script&gt;/, 'pre escaped';

done_testing;
