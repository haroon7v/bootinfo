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

    my $command_result = `system_profiler SPiBridgeDataType -detailLevel mini 2>/dev/null`;
    my $secureboot = "";
    if ($command_result =~ /^\s*Secure Boot:\s*(.+?)\s*$/mi) {
        $secureboot = $1;
        $secureboot =~ s/^\s+//;
        $secureboot =~ s/\s+$//;
    }

    push @{$common->{xmltags}->{BOOTINFO}}, {
        SECUREBOOT => [$secureboot]
    };
}

1;
