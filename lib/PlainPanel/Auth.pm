# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::Auth;
use strict;
use warnings;
use Digest::SHA qw(sha256_hex);
use PlainPanel::Util qw(random_token sign_value verify_signed_value safe_token);

sub new { bless { config => $_[1] }, $_[0] }

sub load_passwords {
    my ($self) = @_;
    my $file = $self->{config}->get('password_file');
    my %users;
    open my $fh, '<', $file or return \%users;
    while (my $line = <$fh>) {
        chomp $line;
        next if $line =~ /\A\s*(?:#|\z)/;
        my ($user, $salt, $hash) = split /:/, $line;
        next unless defined $hash && $user =~ /\A[A-Za-z0-9_.-]{1,64}\z/ && safe_token($salt) && $hash =~ /\A[a-f0-9]{64}\z/;
        $users{$user} = { salt => $salt, hash => $hash };
    }
    close $fh;
    return \%users;
}

sub verify_password {
    my ($self, $user, $password) = @_;
    return 0 unless defined $user && defined $password;
    my $users = $self->load_passwords;
    return 0 unless exists $users->{$user};
    my $calc = sha256_hex($users->{$user}{salt} . ':' . $password);
    return $calc eq $users->{$user}{hash};
}

sub csrf_token {
    my ($self, $user) = @_;
    return sign_value('csrf:' . $user, $self->{config}->get('session_secret'));
}

sub verify_csrf_token {
    my ($self, $user, $token) = @_;
    my $value = verify_signed_value($token, $self->{config}->get('session_secret')) || return 0;
    return $value eq 'csrf:' . $user;
}

sub make_session_cookie {
    my ($self, $user) = @_;
    my $value = join ':', $user, time, random_token(18);
    return sign_value($value, $self->{config}->get('session_secret'));
}

sub user_from_cookie {
    my ($self, $cookie) = @_;
    my $value = verify_signed_value($cookie, $self->{config}->get('session_secret')) || return undef;
    my ($user, $ts) = split /:/, $value;
    return undef unless defined $user && $user =~ /\A[A-Za-z0-9_.-]{1,64}\z/;
    return undef if time - $ts > 12 * 60 * 60;
    return $user;
}

sub make_password_line {
    my ($class, $user, $password) = @_;
    die 'bad username' unless defined $user && $user =~ /\A[A-Za-z0-9_.-]{1,64}\z/;
    my $salt = random_token(18);
    return join(':', $user, $salt, sha256_hex($salt . ':' . $password)) . "\n";
}

1;
