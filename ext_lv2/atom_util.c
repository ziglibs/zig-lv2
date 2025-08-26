#include "atom_util.h"

extern LV2_Atom_Event*
ext_lv2_atom_sequence_begin(const LV2_Atom_Sequence_Body* body)
{
    return lv2_atom_sequence_begin(body);
};

extern LV2_Atom_Property_Body*
ext_lv2_atom_object_next(const LV2_Atom_Property_Body* i)
{
    return lv2_atom_object_next(i);
}

extern bool
ext_lv2_atom_object_is_end(const LV2_Atom_Object_Body*   body,
                           uint32_t                      size,
                           const LV2_Atom_Property_Body* i)
{
    return lv2_atom_object_is_end(body, size, i);
};

extern void
ext_lv2_atom_sequence_clear(LV2_Atom_Sequence* seq) {
    lv2_atom_sequence_clear(seq);
}

extern LV2_Atom_Event*
ext_lv2_atom_sequence_append_event(LV2_Atom_Sequence*    seq,
                                   uint32_t              capacity,
                                   const LV2_Atom_Event* event)
{
    return lv2_atom_sequence_append_event(seq, capacity, event);
}

extern LV2_Atom_Event*
ext_lv2_atom_sequence_next(const LV2_Atom_Event* i)
{
    return lv2_atom_sequence_next(i);
}

extern LV2_Atom_Property_Body*
ext_lv2_atom_object_begin(const LV2_Atom_Object_Body* body)
{
    return lv2_atom_object_begin(body);
}

extern bool
ext_lv2_atom_sequence_is_end(const LV2_Atom_Sequence_Body* body,
                             uint32_t                      size,
                             const LV2_Atom_Event*         i)
{
    return lv2_atom_sequence_is_end(body, size, i);
}
