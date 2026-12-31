# MoErgo's export leaves layer names out of the firmware, so the apps would show numbers. This copies each name from its layer_<Name> node.
/compatible = "zmk,keymap"/,$ s/^\( *\)layer_\([A-Za-z0-9_]*\) {$/& display-name = "\2";/
