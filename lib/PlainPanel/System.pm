# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::System;
use strict;
use warnings;
use POSIX qw(strftime);

sub new { bless { config => $_[1] }, $_[0] }

sub _read_first {
    my ($path) = @_;
    open my $fh, '<', $path or return undef;
    my $v = <$fh>;
    close $fh;
    chomp $v if defined $v;
    return $v;
}

sub capture_cmd {
    my ($self, @cmd) = @_;
    die 'empty command' unless @cmd;
    for my $arg (@cmd) { die 'unsafe undefined argument' unless defined $arg; }
    open my $fh, '-|', @cmd or return (127, "cannot run $cmd[0]: $!");
    my $out = do { local $/; <$fh> } // '';
    close $fh;
    my $code = $? >> 8;
    return ($code, $out);
}

sub dashboard {
    my ($self) = @_;
    my ($u_code, $uptime) = $self->capture_cmd('/usr/bin/uptime');
    my ($uname_code, $uname) = $self->capture_cmd('/usr/bin/uname', '-a');
    my ($df_code, $df) = $self->capture_cmd('/bin/df', '-h');
    my ($id_code, $id) = $self->capture_cmd('/usr/bin/id');
    my $hostname = _read_first('/etc/myname') || _read_first('/proc/sys/kernel/hostname') || 'unknown';
    return {
        hostname => $hostname,
        os       => $uname_code == 0 ? $uname : 'unavailable',
        uptime   => $u_code == 0 ? $uptime : 'unavailable',
        disk     => $df_code == 0 ? $df : 'unavailable',
        memory   => $self->memory_info,
        user     => $id_code == 0 ? $id : 'unavailable',
        time     => strftime('%Y-%m-%d %H:%M:%S %Z', localtime),
    };
}

sub memory_info {
    my ($self) = @_;
    if (-r '/proc/meminfo') {
        open my $fh, '<', '/proc/meminfo';
        my @lines;
        while (<$fh>) { push @lines, $_ if /\A(?:MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree):/; }
        close $fh;
        return join('', @lines) || 'unavailable';
    }
    my ($code, $out) = $self->capture_cmd('/sbin/sysctl', 'hw.physmem');
    return $code == 0 ? $out : 'unavailable';
}

sub services {
    my ($self) = @_;
    return "service viewing disabled\n" unless $self->{config}->get('allow_services');
    my $rcctl = $self->{config}->get('rcctl_path') || '/usr/sbin/rcctl';
    return "rcctl not found at $rcctl\n" unless -x $rcctl;
    my ($code, $out) = $self->capture_cmd($rcctl, 'ls', 'on');
    return $code == 0 ? $out : "rcctl failed\n$out";
}

sub crontab {
    my ($self) = @_;
    return "cron viewing disabled\n" unless $self->{config}->get('allow_cron');
    my ($code, $out) = $self->capture_cmd('/usr/bin/crontab', '-l');
    return $code == 0 ? $out : "no readable crontab or crontab unavailable\n";
}

1;
