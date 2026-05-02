# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::Request;
use strict;
use warnings;

sub new {
    my ($class) = @_;
    my $self = bless { params => {}, method => $ENV{REQUEST_METHOD} || 'GET' }, $class;
    $self->_parse($ENV{QUERY_STRING} || '');
    if ($self->{method} eq 'POST') {
        my $len = $ENV{CONTENT_LENGTH} || 0;
        $len = 0 unless $len =~ /\A\d+\z/;
        die 'POST body too large' if $len > 16_384;
        read(STDIN, my $body, $len) if $len;
        $self->_parse($body || '');
    }
    return $self;
}

sub _parse {
    my ($self, $raw) = @_;
    for my $pair (split /[&;]/, $raw) {
        next unless length $pair;
        my ($k, $v) = split /=/, $pair, 2;
        $k = _url_decode($k // '');
        $v = _url_decode($v // '');
        next unless length $k;
        $self->{params}{$k} = $v;
    }
}

sub _url_decode {
    my ($s) = @_;
    $s =~ tr/+/ /;
    $s =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
    return $s;
}

sub param { return $_[0]->{params}{ $_[1] }; }
sub method { return $_[0]->{method}; }

sub header {
    my ($self, %opts) = @_;
    my $type = $opts{type} || 'text/html; charset=utf-8';
    my $out = "Content-Type: $type\r\n";
    $out .= "Cache-Control: no-store\r\n" if $opts{no_store};
    $out .= "Set-Cookie: $opts{cookie}\r\n" if defined $opts{cookie};
    $out .= "\r\n";
    return $out;
}

sub redirect {
    my ($self, %opts) = @_;
    my $uri = $opts{uri} || '?route=dashboard';
    my $status = $opts{status} || '303 See Other';
    my $out = "Status: $status\r\nLocation: $uri\r\n";
    $out .= "Set-Cookie: $opts{cookie}\r\n" if defined $opts{cookie};
    return $out . "\r\n";
}

sub cookie_header {
    my ($class, %opts) = @_;
    my $name = $opts{name};
    my $value = $opts{value} // '';
    my $path = $opts{path} || '/';
    my $cookie = "$name=$value; Path=$path; HttpOnly; SameSite=Strict";
    $cookie .= '; Secure' if $opts{secure};
    $cookie .= '; Expires=Thu, 01 Jan 1970 00:00:00 GMT' if $opts{expire};
    return $cookie;
}

1;
