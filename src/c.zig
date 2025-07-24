pub usingnamespace @cImport({
    @cInclude("lv2/core/lv2.h");
    @cInclude("lv2/core/lv2_util.h");
    @cInclude("lv2/log/log.h");
    @cInclude("lv2/log/logger.h");
    @cInclude("lv2/urid/urid.h");

    @cInclude("lv2/atom/atom.h");
    //@cInclude("lv2/atom/util.h");
    @cInclude("atom_util.h");
    @cInclude("lv2/atom/forge.h");

    @cInclude("lv2/midi/midi.h");
    @cInclude("lv2/patch/patch.h");

    @cInclude("lv2/state/state.h");
});
