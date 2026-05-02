# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::Util;
use strict;
use warnings;
use Exporter 'import';
use HTML::Entities qw(encode_entities);
use Digest::SHA qw(sha256_hex);
use MIME::Base64 qw(encode_base64url decode_base64url);
use Time::HiRes qw(time);

our @EXPORT_OK = qw(h trim read_file_tail valid_positive_int safe_token sign_value verify_signed_value random_token);

sub h {
    my ($value) = @_;
    $value = '' unless defined $value;
    return encode_entities($value, q{<>&"'});
}

sub trim {
    my ($s) = @_;
    $s = '' unless defined $s;
    $s =~ s/^\s+|\s+$//g;
    return $s;
}

sub valid_positive_int {
    my ($value, $default, $max) = @_;
    return $default unless defined $value && $value =~ /\A\d+\z/;
    $value = int($value);
    return $default if $value < 1;
    return $max if defined $max && $value > $max;
    return $value;
}

sub read_file_tail {
    my ($path, $lines) = @_;
    $lines ||= 100;
    open my $fh, '<', $path or die "cannot open $path: $!";
    my @buf;
    while (my $line = <$fh>) {
        push @buf, $line;
        shift @buf while @buf > $lines;
    }
    close $fh;
    return \@buf;
}

sub safe_token {
    my ($token) = @_;
    return defined($token) && $token =~ /\A[A-Za-z0-9_\-]{22,256}\z/;
}

sub random_token {
    my $bytes = shift || 32;
    open my $urandom, '<:raw', '/dev/urandom' or die "cannot read /dev/urandom: $!";
    read($urandom, my $buf, $bytes) == $bytes or die "short read from /dev/urandom";
    close $urandom;
    return encode_base64url($buf);
}

sub sign_value {
    my ($value, $secret) = @_;
    die 'missing signing secret' unless defined $secret && length $secret >= 24;
    my $sig = sha256_hex($secret . ':' . $value);
    return $value . '.' . $sig;
}

sub verify_signed_value {
    my ($signed, $secret) = @_;
    return undef unless defined $signed && $signed =~ /\A(.+)\.([a-f0-9]{64})\z/s;
    my ($value, $sig) = ($1, $2);
    my $expected = sha256_hex($secret . ':' . $value);
    return undef unless $sig eq $expected;
    return $value;
}

1;
