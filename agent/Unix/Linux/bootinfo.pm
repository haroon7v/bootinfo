package Ocsinventory::Agent::Modules::Bootinfo;

sub new {
    my $name="bootinfo";

    my (undef, $context) = @_;
    my $self = {};

    $self->{logger} = new Ocsinventory::Logger({
        config => $context->{config}
    });

    $self->{logger}->{header} = "[$name]";
    $self->{context} = $context;

    $self->{structure} = {
        name => $name,
        start_handler => undef,
        prolog_writer => undef,
        prolog_reader => undef,
        inventory_handler => $name . "_inventory_handler",
        end_handler => undef
    };

    bless $self;
}

sub bootinfo_inventory_handler {
    my $self = shift;
    my $logger = $self->{logger};
    my $common = $self->{context}->{common};

    my $secureboot = "";

    # Debian/Ubuntu: mokutil is the most common interface.
    my $mokutil = `command -v mokutil 2>/dev/null`;
    if ($mokutil) {
        my $out = `mokutil --sb-state 2>/dev/null`;
        if ($out =~ /SecureBoot\s+enabled/i) {
            $secureboot = "Enabled";
        } elsif ($out =~ /SecureBoot\s+disabled/i) {
            $secureboot = "Disabled";
        } elsif ($out =~ /SecureBoot\s+is\s+enabled/i) {
            $secureboot = "Enabled";
        } elsif ($out =~ /SecureBoot\s+is\s+disabled/i) {
            $secureboot = "Disabled";
        }
    }

    # Fallback: read EFI variable directly when present (UEFI systems).
    if ($secureboot eq "" && -r "/sys/firmware/efi/efivars") {
        my $path = `ls /sys/firmware/efi/efivars/SecureBoot-* 2>/dev/null | head -n 1`;
        $path =~ s/^\s+//;
        $path =~ s/\s+$//;
        if ($path ne "" && -r $path) {
            my $val = `od -An -t u1 -j 4 -N 1 "$path" 2>/dev/null`;
            $val =~ s/^\s+//;
            $val =~ s/\s+$//;
            if ($val eq "1") {
                $secureboot = "Enabled";
            } elsif ($val eq "0") {
                $secureboot = "Disabled";
            }
        }
    }

    push @{$common->{xmltags}->{BOOTINFO}}, {
        SECUREBOOT => [$secureboot]
    };
}

1;
