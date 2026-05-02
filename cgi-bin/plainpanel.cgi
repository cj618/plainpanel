#!/usr/bin/env perl
# Copyright (c) 2026 C R Jervis
# SPDX-License-Identifier: BSD-2-Clause
use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/../lib";
use PlainPanel::App;

PlainPanel::App->new->run;
