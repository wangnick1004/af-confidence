# PyMOL script written by af-confidence 0.1.0
# Run it in PyMOL with File > Run Script..., or type:  @/path/to/this_file.pml
# NOTE: it starts with 'delete all', which removes all objects loaded in PyMOL.
# Cartoon: AlphaFold DB pLDDT colors (dark blue > 90, light blue 70-90, yellow 50-70,
#   orange < 50). Side chains of checked positions: green = OK as written,
#   magenta = Fixed strong, violet = Fixed medium, white = Ambiguous (labels end with '?').
# Named selections: afc_m<model>_<track>.
delete all
set_color afc_plddt_vlow, [255, 125, 69]
set_color afc_plddt_low, [255, 219, 19]
set_color afc_plddt_high, [101, 203, 243]
set_color afc_plddt_vhigh, [0, 83, 214]
#
# Model 1: ALDH2 -> P05091, AF-P05091-F1  https://alphafold.ebi.ac.uk/entry/AF-P05091-F1
load https://alphafold.ebi.ac.uk/files/AF-P05091-F1-model_v6.cif, AF_P05091_F1
hide everything, AF_P05091_F1
show cartoon, AF_P05091_F1
color afc_plddt_vlow, AF_P05091_F1
color afc_plddt_low, AF_P05091_F1 and b > 50
color afc_plddt_high, AF_P05091_F1 and b > 70
color afc_plddt_vhigh, AF_P05091_F1 and b > 90
#   E487K -> 504 (annotated_offset, strong)
#   E479K -> 496 (annotated_offset, strong)
#   R84G -> 84 as written, or 101 (ambiguous_match)
select afc_m1_fixed_strong, AF_P05091_F1 and chain A and resi 496+504
show sticks, afc_m1_fixed_strong and not name N+C+O
show spheres, afc_m1_fixed_strong and not name N+C+O+CA
set sphere_scale, 0.6, afc_m1_fixed_strong
color magenta, afc_m1_fixed_strong and not name N+C+O+CA
select afc_m1_ambiguous, AF_P05091_F1 and chain A and resi 84+101
show sticks, afc_m1_ambiguous and not name N+C+O
show spheres, afc_m1_ambiguous and not name N+C+O+CA
set sphere_scale, 0.6, afc_m1_ambiguous
color white, afc_m1_ambiguous and not name N+C+O+CA
label AF_P05091_F1 and chain A and resi 84 and name CA, "R84G?"
label AF_P05091_F1 and chain A and resi 101 and name CA, "R84G?"
label AF_P05091_F1 and chain A and resi 496 and name CA, "E479K"
label AF_P05091_F1 and chain A and resi 504 and name CA, "E487K"
#
deselect
set grid_mode, 0
orient
