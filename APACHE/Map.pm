package Apache::Ocsinventory::Plugins::Bootinfo::Map;
 
use strict;
 
use Apache::Ocsinventory::Map;

$DATA_MAP{bootinfo} = {
	mask => 0,
		multi => 1,
		auto => 1,
		delOnReplace => 1,
		sortBy => 'AUOPTIONS',
		writeDiff => 0,
		cache => 0,
		fields => {
            SECUREBOOT => {},
	    }
};
