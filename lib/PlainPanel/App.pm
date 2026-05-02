# Copyright (c) 2026 Christopher Robert Jervis
# SPDX-License-Identifier: BSD-2-Clause
package PlainPanel::App;
use strict;
use warnings;
use PlainPanel::Request;
use PlainPanel::Config;
use PlainPanel::Auth;
use PlainPanel::Render qw();
use PlainPanel::System;
use PlainPanel::Util qw(h read_file_tail valid_positive_int trim random_token);

sub new {
    my ($class, %args) = @_;
    my $config = $args{config} || PlainPanel::Config->load($args{config_path});
    return bless { req => PlainPanel::Request->new, config => $config, auth => PlainPanel::Auth->new($config), sys => PlainPanel::System->new($config) }, $class;
}

sub run {
    my ($self) = @_;
    my $q = $self->{req};
    my $user = $self->_current_user;
    my $route = $q->param('route') || 'dashboard';
    if ($route eq 'login') { return $self->_login; }
    if ($route eq 'logout') { return $self->_logout; }
    return $self->_login_form unless $user;
    my $body = $route eq 'logs'     ? $self->_logs
             : $route eq 'services' ? $self->_services
             : $route eq 'cron'     ? $self->_cron
             : $self->_dashboard;
    print $q->header(type => 'text/html; charset=utf-8', no_store => 1);
    print PlainPanel::Render::page(title => 'PlainPanel', body => $body, user => $user, csrf => $self->{auth}->csrf_token($user));
}

sub _cookie_value {
    my ($self, $name) = @_;
    my $raw = $ENV{HTTP_COOKIE} || '';
    for my $pair (split /;\s*/, $raw) {
        my ($k, $v) = split /=/, $pair, 2;
        return $v if defined $k && $k eq $name;
    }
    return undef;
}

sub _current_user {
    my ($self) = @_;
    return $self->{auth}->user_from_cookie($self->_cookie_value('plainpanel_session'));
}

sub _login_form {
    my ($self, $msg) = @_;
    my $q = $self->{req};
    my $body = '<section class="card"><h2>Login</h2>' . (defined $msg ? '<p class="warn">'.h($msg).'</p>' : '') . '<form method="post" action="?route=login"><label>User <input name="user" autocomplete="username"></label><label>Password <input name="password" type="password" autocomplete="current-password"></label><button type="submit">Enter</button></form><p class="small">Use HTTPS or a trusted private network. This prototype is not for public exposure.</p></section>';
    print $q->header(type => 'text/html; charset=utf-8', no_store => 1);
    print PlainPanel::Render::page(title => 'PlainPanel login', body => $body);
}

sub _login {
    my ($self) = @_;
    return $self->_login_form('POST required') unless $self->{req}->method eq 'POST';
    my $user = trim($self->{req}->param('user'));
    my $pass = $self->{req}->param('password');
    return $self->_login_form('Invalid login') unless $self->{auth}->verify_password($user, $pass);
    my $cookie = PlainPanel::Request->cookie_header(name => 'plainpanel_session', value => $self->{auth}->make_session_cookie($user), path => '/', secure => 0);
    print $self->{req}->redirect(uri => '?route=dashboard', cookie => $cookie, status => '303 See Other');
}

sub _logout {
    my ($self) = @_;
    my $user = $self->_current_user;
    if ($self->{req}->method ne 'POST' || !$user || !$self->{auth}->verify_csrf_token($user, $self->{req}->param('csrf'))) {
        print $self->{req}->header(type => 'text/plain; charset=utf-8', no_store => 1);
        print "Forbidden: POST logout with a valid CSRF token is required.\n";
        return;
    }
    my $cookie = PlainPanel::Request->cookie_header(name => 'plainpanel_session', value => '', path => '/', expire => 1);
    print $self->{req}->redirect(uri => '?route=dashboard', cookie => $cookie, status => '303 See Other');
}

sub _dashboard {
    my ($self) = @_;
    my $d = $self->{sys}->dashboard;
    return '<section class="card"><h2>Dashboard</h2><dl>' .
        '<dt>Hostname</dt><dd>'.h($d->{hostname}).'</dd>' .
        '<dt>Server time</dt><dd>'.h($d->{time}).'</dd>' .
        '<dt>Current user</dt><dd>'.h($d->{user}).'</dd>' .
        '</dl><h3>OS / kernel</h3>'.PlainPanel::Render::pre_block($d->{os}).
        '<h3>Uptime / load</h3>'.PlainPanel::Render::pre_block($d->{uptime}).
        '<h3>Disk usage</h3>'.PlainPanel::Render::pre_block($d->{disk}).
        '<h3>Memory</h3>'.PlainPanel::Render::pre_block($d->{memory}).'</section>';
}

sub _logs {
    my ($self) = @_;
    my $q = $self->{req};
    my @logs = $self->{config}->log_files;
    my $selected = $q->param('path') || ($logs[0] ? $logs[0]{path} : '');
    my $lines = valid_positive_int($q->param('lines'), 100, 500);
    my $filter = trim($q->param('filter'));
    my $body = '<section class="card"><h2>Log viewer</h2><form method="get"><input type="hidden" name="route" value="logs"><label>File <select name="path">';
    for my $entry (@logs) {
        my $sel = $entry->{path} eq $selected ? ' selected' : '';
        $body .= '<option value="'.h($entry->{path}).'"'.$sel.'>'.h($entry->{name}).'</option>';
    }
    $body .= '</select></label><label>Lines <input name="lines" value="'.h($lines).'" size="4"></label><label>Filter <input name="filter" value="'.h($filter).'"></label><button>View</button></form>';
    my $allowed = $self->{config}->allowed_log_path($selected);
    if (!$allowed) { $body .= '<p class="warn">No allowed log selected.</p>'; }
    else {
        eval {
            my $arr = read_file_tail($allowed->{path}, $lines);
            my @out = length($filter) ? grep { index($_, $filter) >= 0 } @$arr : @$arr;
            $body .= PlainPanel::Render::pre_block(join('', @out));
            1;
        } or do { $body .= '<p class="warn">'.h($@).'</p>'; };
    }
    return $body . '</section>';
}

sub _services {
    my ($self) = @_;
    return '<section class="card"><h2>Service status</h2><p>Read-only OpenBSD rcctl view. Start/stop/restart is intentionally not implemented.</p>'.PlainPanel::Render::pre_block($self->{sys}->services).'</section>';
}

sub _cron {
    my ($self) = @_;
    return '<section class="card"><h2>Cron viewer</h2><p>Read-only current-user crontab display.</p>'.PlainPanel::Render::pre_block($self->{sys}->crontab).'</section>';
}

1;
