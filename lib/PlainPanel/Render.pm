# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::Render;
use strict;
use warnings;
use PlainPanel::Util qw(h);

sub page {
    my (%args) = @_;
    my $title = h($args{title} || 'PlainPanel');
    my $body  = $args{body} || '';
    my $logout = '';
    if (defined $args{user}) {
        my $csrf = h($args{csrf} || '');
        $logout = '<form class="logout" method="post" action="?route=logout"><input type="hidden" name="csrf" value="' . $csrf . '"><button type="submit">Logout</button></form>';
    }
    my $user  = defined $args{user} ? '<span class="user">' . h($args{user}) . '</span>' : '';
    return "<!doctype html>\n<html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>$title</title><link rel=\"stylesheet\" href=\"/plainpanel/static/plainpanel.css\"></head><body><header><h1>PlainPanel</h1><nav><a href=\"?route=dashboard\">Dashboard</a><a href=\"?route=logs\">Logs</a><a href=\"?route=services\">Services</a><a href=\"?route=cron\">Cron</a><a href=\"?route=logout\">Logout</a></nav>$logout$user</header><main>$body</main><footer>PlainPanel prototype · read-only by default · BSD style</footer></body></html>";
}

sub pre_block {
    my ($text) = @_;
    return '<pre>' . h($text) . '</pre>';
}

1;
