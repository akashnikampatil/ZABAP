*&---------------------------------------------------------------------*
*& Report ZEINVOICE_CR_DR_JSON_GEN
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zeinvoice_cr_dr_json_gen.

INCLUDE zeinvoice_cr_dr_json_gen_top.
INCLUDE zeinvoice_cr_dr_json_gen_class.

START-OF-SELECTION.
  PERFORM load_data.
  PERFORM create_fcat.
  PERFORM show_output_sumry.

  CALL SCREEN 100.

  INCLUDE zeinvoice_cr_dr_json_gen_forms.
