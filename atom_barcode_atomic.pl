# ======================================================================
#  atom_barcode_atomic.pl
#  Author: Jacek Łaszewski (Jacek)
#  Script Name: Atomic Barcode (64-bit)
#  Version: 1.0-stable
#  Description:
#      Generates a 64‑bit atomic barcode based on session time.
#      Fully compatible with older irssi versions.
#      No warnings, no uninitialized values, safe callbacks.
# ======================================================================

use strict;
no warnings;
use Irssi;
use Irssi::TextUI;
use Digest::SHA qw(sha256_hex);

# Initial placeholder (prevents uninitialized warnings)
our $barcode = '||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||';

sub hex_to_bin_64 {
    my ($hex) = @_;
    my $bin = '';

    foreach my $c (split //, $hex) {
        $bin .= sprintf("%04b", hex($c));
    }

    return $bin;
}

sub update_barcode {

    my $ts = time();
    my $hash = sha256_hex($ts);
    my $hex64 = substr($hash, 0, 16);

    my $bin = hex_to_bin_64($hex64);

    my $out = $bin;
    $out =~ s/0/|/g;
    $out =~ s/1/█/g;

    # Only update if valid
    if (defined $out && length $out > 0) {
        $barcode = $out;
    }

    Irssi::statusbar_items_redraw('atom_barcode_atomic');
}

sub atom_barcode_atomic_sb {
    my ($item, $get_size_only) = @_;

    # Guaranteed safe output
    my $out = (defined $barcode && length $barcode > 0)
        ? $barcode
        : '||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||';

    $item->default_handler(
        $get_size_only,
        "{sb $out}",
        undef,
        1
    );
}

# Register statusbar item (string callback for old irssi)
Irssi::statusbar_item_register('atom_barcode_atomic', 0, 'atom_barcode_atomic_sb');

# Update every 500 ms (safe for old irssi)
Irssi::timeout_add(500, 'update_barcode', undef);

# ======================================================================
#  End of script — created for AA by Tata. <3
# ======================================================================
