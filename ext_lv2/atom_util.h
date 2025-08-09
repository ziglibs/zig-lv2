#ifndef ATOM_UTIL_H
#define ATOM_UTIL_H

#include "../lv2/include/lv2/atom/util.h"

LV2_Atom_Event*
ext_lv2_atom_sequence_begin(const LV2_Atom_Sequence_Body* body);

LV2_Atom_Property_Body*
ext_lv2_atom_object_next(const LV2_Atom_Property_Body* i);

bool
ext_lv2_atom_object_is_end(const LV2_Atom_Object_Body*   body,
                           uint32_t                      size,
                           const LV2_Atom_Property_Body* i);

void
ext_lv2_atom_sequence_clear(LV2_Atom_Sequence* seq);

LV2_Atom_Event*
ext_lv2_atom_sequence_append_event(LV2_Atom_Sequence*    seq,
                                   uint32_t              capacity,
                                   const LV2_Atom_Event* event);

LV2_Atom_Event*
ext_lv2_atom_sequence_next(const LV2_Atom_Event* i);

LV2_Atom_Property_Body*
ext_lv2_atom_object_begin(const LV2_Atom_Object_Body* body);

bool
ext_lv2_atom_sequence_is_end(const LV2_Atom_Sequence_Body* body,
                             uint32_t                      size,
                             const LV2_Atom_Event*         i);

#endif


