# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::Config;
use strict;
use warnings;
use Cwd qw(abs_path);
use PlainPanel::Util qw(trim);

sub load {
    my ($class, $path) = @_;
    $path ||= $ENV{PLAINPANEL_CONFIG} || './examples/plainpanel.conf';
    my %cfg = (
        app_name       => 'PlainPanel',
        session_secret => 'CHANGE-ME-plainpanel-development-secret',
        password_file  => './examples/plainpanel.passwd',
        log_files      => [],
        allow_cron     => 1,
        allow_services => 1,
        rcctl_path     => '/usr/sbin/rcctl',
    );
    open my $fh, '<', $path or die "cannot read config $path: $!";
    while (my $line = <$fh>) {
        chomp $line;
        $line =~ s/#.*$//;
        $line = trim($line);
        next unless length $line;
        die "bad config line $." unless $line =~ /\A([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\z/;
        my ($k, $v) = ($1, trim($2));
        if ($k eq 'log_file') {
            push @{ $cfg{log_files} }, _normal_log_entry($v);
        } elsif ($k =~ /\A(?:allow_cron|allow_services)\z/) {
            $cfg{$k} = ($v =~ /\A(?:1|yes|true|on)\z/i) ? 1 : 0;
        } else {
            $cfg{$k} = $v;
        }
    }
    close $fh;
    return bless \%cfg, $class;
}

sub _normal_log_entry {
    my ($value) = @_;
    my ($name, $path) = split /:/, $value, 2;
    die "log_file must be Name:/absolute/path" unless defined $path && $path =~ m{\A/};
    die "bad log label" unless $name =~ /\A[A-Za-z0-9 ._\-]{1,64}\z/;
    return { name => $name, path => $path };
}

sub get { return $_[0]->{ $_[1] }; }
sub log_files { return @{ $_[0]->{log_files} || [] }; }

sub allowed_log_path {
    my ($self, $requested) = @_;
    return undef unless defined $requested && $requested =~ m{\A/} && $requested !~ m{(?:^|/)\.\.(?:/|$)};
    my $real_req = abs_path($requested) || return undef;
    for my $entry ($self->log_files) {
        my $real_allowed = abs_path($entry->{path}) || $entry->{path};
        return $entry if $real_req eq $real_allowed;
    }
    return undef;
}

1;
