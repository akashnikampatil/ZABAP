*&---------------------------------------------------------------------*
*& Include          ZSD_F001_TAX_INVOICE_LCL
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Include          ZSD_F001_TAX_INVOICE_LCL
*&---------------------------------------------------------------------*

CLASS lcl_tax_invoice DEFINITION FINAL.

  PUBLIC SECTION.

    METHODS: select_invoice_data
      IMPORTING
        im_vbeln  TYPE vbeln
      EXPORTING
        ex_output TYPE zsd_f001_s_tax_invoice
        ex_pack   TYPE zsd_pack_list_items.        "Insert ZK 23.05.2019

    DATA: lv_sto_flag  TYPE flag,
          lv_rate_flag TYPE flag,   "ZGST Rate
          lv_cond_flag TYPE flag.

  PRIVATE SECTION.

*Type Declaration
    TYPES: lty_t_range TYPE RANGE OF adrnr,
           BEGIN OF lty_s_adrc,
             addrnumber TYPE adrnr,
             name1      TYPE adrc-name1,
             name2      TYPE adrc-name2,
             name_co    TYPE adrc-name_co,
             city1      TYPE adrc-city1,
             city2      TYPE adrc-city2,
             post_code1 TYPE adrc-post_code1,
             street     TYPE adrc-street,
             house_num1 TYPE adrc-house_num1,
             str_suppl1 TYPE adrc-str_suppl1,
             str_suppl2 TYPE adrc-str_suppl2,
             str_suppl3 TYPE adrc-str_suppl3,
             location   TYPE adrc-location,
             country    TYPE adrc-country,
             landx      TYPE landx,
             region     TYPE adrc-region,
             bezei      TYPE bezei,
             tel_number TYPE adrc-tel_number,
             fax_number TYPE adrc-fax_number,
           END OF lty_s_adrc.

    TYPES: lty_t_adrc TYPE STANDARD TABLE OF lty_s_adrc.

    DATA: lt_adrnr_range TYPE RANGE OF adrnr,
          lt_delv_range  TYPE RANGE OF vbeln,
          lt_docflow     TYPE tdt_docflow,
          lv_lfart       TYPE lfart,
          lv_chk1        TYPE prcd_elements-kbetr.


*Method defination
    METHODS: get_company_details
      IMPORTING
        im_bukrs   TYPE bukrs
      EXPORTING
        ex_company TYPE zsd_s_company,

      get_adress_data
        IMPORTING
          im_adrnr_range TYPE lty_t_range
        EXPORTING
          ex_adrc_tab    TYPE lty_t_adrc,

      spell_amount
        IMPORTING
          im_amount      TYPE netwr
          im_currency    TYPE waers OPTIONAL
        EXPORTING
          ex_amt_in_wrds TYPE csequence.

ENDCLASS.

CLASS lcl_tax_invoice IMPLEMENTATION.
  METHOD select_invoice_data.
    TYPES:
      BEGIN OF lty_komv,
        knumv TYPE komv-knumv,
        kposn TYPE komv-kposn,
        kschl TYPE komv-kschl,
        kbetr TYPE konv-kbetr,
        kpein TYPE konv-kpein,
        kwert TYPE komv-kwert,
        kinak TYPE kinak,
      END OF lty_komv,

*      { BOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
      BEGIN OF lty_condty_tcs,
        kschl TYPE kscha,
      END OF lty_condty_tcs,
*      } EOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)

      lty_prcd_elements TYPE SORTED TABLE OF lty_komv
              WITH NON-UNIQUE KEY knumv kposn kschl
              WITH NON-UNIQUE SORTED KEY key COMPONENTS kschl.

    DATA: lt_prcd_elements  TYPE  lty_prcd_elements,
          lt_condtyp_tcs    TYPE HASHED TABLE OF lty_condty_tcs WITH UNIQUE KEY kschl, "added by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
          lt_lines          TYPE STANDARD TABLE OF tline,
          lv_waers          TYPE waers,
          lv_sub_total      TYPE netwr,
          lv_pack_sub_total TYPE netwr,
          lv_tax_total      TYPE netwr,
          lv_auart          TYPE vbak-auart,
          lv_taxes          TYPE string,
          lv_maktx          TYPE string.

    CLEAR: ex_output.

    IF im_vbeln IS NOT INITIAL.

      SELECT SINGLE
        vbeln,
        fkart,
        waerk,
        vkorg, "INSERT++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
        knumv,
        fkdat,
        kurrf, "INSERT++ - ANKIT - 30/05/2019 - INVOICE FORM LAYOUT CHANGES
        zterm,
        zlsch,
        bukrs,
        kunrg, "ship to
        kunag, "sold to
        xblnr,
        mwsbk,
        bupla FROM vbrk
        INTO @DATA(ls_vbrk) WHERE vbeln = @im_vbeln.
      IF sy-subrc = 0.
        "BOC++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
        SELECT SINGLE vkorg, vtext FROM tvkot
          INTO @DATA(ls_tvkot)
          WHERE spras = @sy-langu AND vkorg = @ls_vbrk-vkorg.
        IF sy-subrc EQ 0.
          TRANSLATE ls_tvkot-vtext TO UPPER CASE.
        ENDIF.
        "EOC++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
* Pass Invoice header data
        ex_output-header-invoice_no = ls_vbrk-vbeln.
        ex_output-header-invoice_date = ls_vbrk-fkdat.
        ex_output-header-fkart = ls_vbrk-fkart.
        ex_output-header-bupla = ls_vbrk-bupla.
        ex_output-header-zterm = ls_vbrk-zterm.
        ex_output-header-xblnr = ls_vbrk-xblnr.
        gv_fkart = ls_vbrk-fkart.
*        ex_output-header-xblnr_x = abap_true.
*        IF ls_vbrk-fkart EQ 'ZSN'.
*          ex_output-header-invoice_no = ls_vbrk-vbeln.
*          ex_output-header-xblnr = ls_vbrk-xblnr.
*          ex_output-header-xblnr_x = abap_false.
*        ENDIF.
        ex_output-header-waers = ls_vbrk-waerk.
*get Ship to address from delivery
        CALL FUNCTION 'SD_DOCUMENT_FLOW_GET'
          EXPORTING
            iv_docnum  = ls_vbrk-vbeln
          IMPORTING
            et_docflow = lt_docflow.
        READ TABLE lt_docflow ASSIGNING FIELD-SYMBOL(<lfs_docflow>) WITH KEY  vbtyp_n = 'J'.
        IF sy-subrc = 0.
          DATA(lv_delivery) = <lfs_docflow>-vbeln.
*          DATA(lv_del) = <lfs_docflow>-vbeln.  "Insert ZK 23.05.2019
          LOOP AT lt_docflow INTO DATA(ls_docflow) WHERE vbtyp_n = 'J'.
            APPEND VALUE #( low = ls_docflow-vbeln
                            sign = 'I'
                            option = 'EQ' ) TO lt_delv_range.
          ENDLOOP.
        ELSE.
          READ TABLE lt_docflow ASSIGNING <lfs_docflow> WITH KEY  vbtyp_n = 'H'.
          IF sy-subrc = 0.
            lv_delivery = <lfs_docflow>-vbeln.
          ENDIF.
        ENDIF.

*          *****************************************************************************
*        Added as ouput for slow for some document types - Entries in LIPS were exceeding.
        LOOP AT lt_docflow INTO DATA(ls_docflow1) WHERE vbtyp_n = 'B'
                                                    OR vbtyp_n = 'U'
                                                    OR vbtyp_n = '2'
                                                    OR vbtyp_n = 'L'
                                                    OR vbtyp_n = 'P'
                                                    OR vbtyp_n = 'H'
                                                    OR vbtyp_n = 'T'
                                                    OR vbtyp_n = 'O'
                                                    OR vbtyp_n = '+'.
          APPEND VALUE #( low = ls_docflow1-vbeln
                          sign = 'I'
                          option = 'EQ' ) TO lt_delv_range.
        ENDLOOP.
*          *****************************************************************************

*Purchase order for STO
        READ TABLE lt_docflow ASSIGNING <lfs_docflow> WITH KEY  vbtyp_n = 'V'.
        IF sy-subrc = 0.
*supply plant
          DATA(lv_po) = <lfs_docflow>-vbeln.
          SELECT SINGLE reswk
            INTO @DATA(lv_supply_plant)
            FROM ekko WHERE ebeln = @lv_po.
        ENDIF.
        IF lv_delivery IS NOT INITIAL.
          SELECT SINGLE lfart
                       kunnr
            FROM likp
            INTO (lv_lfart,ls_vbrk-kunrg)
            WHERE vbeln = lv_delivery.
          IF sy-subrc = 0.
          ENDIF.
        ENDIF.

*Begin Insert ZK
        SELECT vbeln, posnr, matnr, lfimg
          FROM lips
          INTO TABLE @DATA(lt_lips)
          WHERE vbeln IN @lt_delv_range. "EQ @lv_del.
        IF lt_lips IS NOT INITIAL.
*          SORT lt_lips BY posnr.
*          DELETE lt_lips WHERE lfimg IS INITIAL.
          SELECT matnr, maktx
            FROM makt
            INTO TABLE @DATA(lt_makt)
            FOR ALL ENTRIES IN @lt_lips
            WHERE matnr EQ @lt_lips-matnr
              AND spras EQ 'E'.
        ENDIF.

        READ TABLE lt_docflow ASSIGNING <lfs_docflow> WITH KEY  vbtyp_n = 'C'.
        IF sy-subrc = 0.
          DATA(lv_so) = <lfs_docflow>-vbeln.
          SELECT SINGLE kunnr
            FROM vbak
            INTO @DATA(lv_kunnr)
            WHERE vbeln  = @lv_so.
          IF sy-subrc EQ 0.
            ex_pack-header-kunnr = lv_kunnr.
            SELECT SINGLE name1
              FROM kna1
              INTO @DATA(lv_name1)
             WHERE kunnr = @lv_kunnr.
            IF sy-subrc EQ 0.
              ex_pack-header-name = lv_name1.
            ENDIF.

            SELECT SINGLE bstkd
              FROM vbkd
              INTO @DATA(lv_bstkd)
              WHERE vbeln EQ @lv_so.
            IF sy-subrc EQ 0.
              ex_pack-header-po_no = lv_bstkd.
            ENDIF.
          ENDIF.
        ENDIF.

        IF gv_fkart EQ 'ZFX'.
          DATA(lt_docflow_temp) = lt_docflow[].
          DELETE lt_docflow_temp WHERE vbtyp_n NE 'C'.
          IF lt_docflow_temp[] IS NOT INITIAL.
            SELECT vbeln, posnr, bstkd FROM vbkd
              INTO TABLE @DATA(lt_vbkd)
              FOR ALL ENTRIES IN @lt_docflow_temp
              WHERE vbeln EQ @lt_docflow_temp-vbeln.
            IF sy-subrc EQ 0.
              SORT lt_vbkd BY vbeln posnr.
            ENDIF.
          ENDIF.
        ENDIF.

        ex_pack-header-curr_date = |{ sy-datum+6(2) }.{ sy-datum+4(2) }.{ sy-datum+0(4) }|.

        IF gv_fkart EQ 'ZFX'.
          ex_pack-header-logo1 = abap_true.
        ELSE.
          ex_pack-header-logo2 = abap_true.
        ENDIF.

*End Insert ZK

*get payment term description
        SELECT SINGLE vtext FROM tvzbt
          INTO ex_output-header-vtext
          WHERE  zterm = ls_vbrk-zterm
          AND spras = sy-langu.

*get document type
        SELECT SINGLE tvfk~fkart,
               tvfk~vbtyp,
               tvfkt~vtext
           FROM tvfk
          LEFT OUTER JOIN tvfkt ON tvfk~fkart = tvfkt~fkart
          INTO @DATA(ls_tvfk)
          WHERE tvfk~fkart = @ls_vbrk-fkart
          AND tvfkt~spras = @sy-langu.
        IF sy-subrc = 0.
          IF ls_tvfk-fkart EQ 'ZRL'.

            lv_cond_flag = 'X'.
          ENDIF.
          CASE ls_tvfk-fkart.

              "Tax invoice/ return invoice/STO inter State
            WHEN 'F2' OR 'RE'.
              ex_output-header-consignee_x = abap_true.
              DATA(lv_tax_flag) = abap_true.
              DATA(lv_amb_flag) = abap_true.
              IF ls_tvfk-vbtyp EQ 'M'.
                ex_output-header-doc_no_title = TEXT-001.
                ex_output-header-title = TEXT-010.
              ELSEIF ls_tvfk-vbtyp EQ 'O'.
                ex_output-header-doc_no_title = TEXT-002.
                ex_output-header-title = TEXT-011.
              ELSE.
                ex_output-header-title = ls_tvfk-vtext.
              ENDIF.

            WHEN 'ZGST'.
              "inter state STO
              ex_output-header-consignee_x = abap_true.
              lv_tax_flag = abap_true.
              lv_amb_flag = abap_true.
              IF ls_tvfk-vbtyp EQ 'M'.
                ex_output-header-doc_no_title = TEXT-001.
                ex_output-header-title = TEXT-010.
              ELSEIF ls_tvfk-vbtyp EQ 'O'.
                ex_output-header-doc_no_title = TEXT-002.
                ex_output-header-title = TEXT-011.
              ELSE.
                ex_output-header-title = ls_tvfk-vtext.
              ENDIF.

*check Intra Region STO invoice
              SELECT SINGLE regio FROM t001w INTO @DATA(lv_supply_regio) WHERE werks = @lv_supply_plant.
              SELECT SINGLE regio FROM kna1 INTO @DATA(lv_rec_regio) WHERE kunnr = @ls_vbrk-kunrg.
              IF ( lv_supply_regio  EQ lv_rec_regio ) AND
                  ls_vbrk-fkart EQ 'ZGST' AND lv_lfart EQ 'NL'.

                lv_sto_flag = abap_true.

                CLEAR :lv_tax_flag,lv_amb_flag.

                ex_output-header-title = TEXT-016.
*                ex_output-header-invoice_no = ls_vbrk-vbeln.
*                ex_output-header-xblnr = ls_vbrk-xblnr.
*                ex_output-header-xblnr_x = abap_false.
              ENDIF.
              IF ls_vbrk-fkart EQ 'ZGST'.
                lv_rate_flag = abap_true.
              ENDIF.
            WHEN 'ZIST'.
              ex_output-header-title = TEXT-016.
              ex_output-header-doc_no_title = TEXT-028.
            WHEN 'G2'.
              lv_tax_flag = abap_true.
              IF ls_tvfk-vbtyp EQ 'O'.
                ex_output-header-doc_no_title = TEXT-002.
                ex_output-header-title = TEXT-011.
              ELSE.
                ex_output-header-title = ls_tvfk-vtext.
              ENDIF.
            WHEN 'L2'.
              lv_tax_flag = abap_true.
              IF ls_tvfk-vbtyp EQ 'P'.
                ex_output-header-doc_no_title = TEXT-003.
                ex_output-header-title = TEXT-012.
              ELSE.
                ex_output-header-title = ls_tvfk-vtext.
              ENDIF.
            WHEN 'F5' OR 'F8'.
              IF ( ls_tvfk-vbtyp EQ 'U' AND ls_tvfk-fkart EQ 'F5' ) OR  ls_tvfk-fkart EQ 'F8'.
                ex_output-header-title = TEXT-004.
              ELSE.
                ex_output-header-title = ls_tvfk-vtext.
              ENDIF.
*Begin Insert ZK - Tax in Delivery Challan
              lv_tax_flag = abap_true.
              lv_amb_flag = abap_true.
            WHEN 'ZFX'.
              "export
              lv_tax_flag = abap_true.
              lv_amb_flag = abap_true.
              ex_output-header-consignee_x = abap_true.
              ex_output-header-endorsement_head = TEXT-027.
              ex_output-header-endorsement = TEXT-025 && TEXT-026.  "&& cl_abap_char_utilities=>cr_lf
              SELECT SINGLE low FROM tvarvc INTO ex_output-header-dynamic_text
                WHERE name = 'ZSD_INVOICE_TEXT'
                  AND type = 'P'.
              IF sy-subrc <> 0.
                CLEAR ex_output-header-dynamic_text.
              ENDIF.
              IF ls_tvfk-vbtyp EQ 'M'.
                ex_output-header-doc_no_title = TEXT-001.
                ex_output-header-title = TEXT-023.
              ENDIF.
*End Insert ZK
            WHEN 'ZSN'.
              lv_tax_flag = abap_true.
              lv_amb_flag = abap_true.
              ex_output-header-title = TEXT-013.
            WHEN 'ZRL'.
              ex_output-header-title = TEXT-004.
            WHEN OTHERS.
              ex_output-header-title = ls_tvfk-vtext.
          ENDCASE.
        ENDIF.

*        "BOC++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
*        IF ex_output-header-title = TEXT-010.
*          IF ls_tvkot-vtext CS TEXT-021. "DOMESTIC
*            CONCATENATE ex_output-header-title TEXT-021 INTO ex_output-header-title
*              SEPARATED BY space.
*          ELSEIF ls_tvkot-vtext CS TEXT-022. "EXPORT
*
*            CONCATENATE ex_output-header-title TEXT-022 INTO ex_output-header-title
*              SEPARATED BY space.
*          ENDIF.
*        ENDIF.
*        "EOC++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES

*get condition value for tax
        SELECT knumv,
               kposn,
               kschl,
               kbetr,
               kpein,
               kwert,
               kinak
          FROM prcd_elements
          INTO TABLE @lt_prcd_elements
          WHERE knumv = @ls_vbrk-knumv.
        IF sy-subrc = 0.
          DELETE lt_prcd_elements WHERE kschl EQ 'ZPF2' AND kwert IS INITIAL.
          IF gv_fkart EQ 'ZFX'.
            DELETE lt_prcd_elements WHERE kposn IS INITIAL.
          ENDIF.
          IF lv_tax_flag EQ abap_true.
            IF line_exists( lt_prcd_elements[ kschl = 'JOCG' ] ).
              ex_output-header-cgst_perc =   | CGST |.
              ex_output-header-cgst_x =   abap_true.
            ELSE.
              ex_output-header-cgst_x =   abap_false.
            ENDIF.

            IF line_exists( lt_prcd_elements[ kschl = 'JOSG' ] ).
              ex_output-header-sgst_perc =   | SGST |.
              ex_output-header-sgst_x =   abap_true.
            ELSE.
              ex_output-header-sgst_x =   abap_false.
            ENDIF.

            IF line_exists( lt_prcd_elements[ kschl = 'JOIG' ] ).
              ex_output-header-igst_perc =   | IGST |.
              ex_output-header-igst_x =   abap_true.
            ELSE.
              ex_output-header-igst_x =   abap_false.
            ENDIF.
*TCS
            IF "line_exists( lt_prcd_elements[ kschl = 'JTCS' ] ) OR "Commented by Prashanth.A.B Ticket# 2157 26.07.2021
*              { BOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
               line_exists( lt_prcd_elements[ kschl = 'JTC1' ] ) OR  "Additional check for JTC1, JTC2
               line_exists( lt_prcd_elements[ kschl = 'JTC2' ] ) OR   "and JWTS Condition types
               line_exists( lt_prcd_elements[ kschl = 'JWTS' ] ).
*              } EOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
              ex_output-header-tcs_x =   abap_true.
            ELSE.
              ex_output-header-tcs_x =   abap_false.
            ENDIF.

            IF line_exists( lt_prcd_elements[ kschl = 'ZAIR' ] ) OR
               line_exists( lt_prcd_elements[ kschl = 'ZROD' ] ) OR
               line_exists( lt_prcd_elements[ kschl = 'ZTRN' ] ) OR
               line_exists( lt_prcd_elements[ kschl = 'ZSHP' ] ).
              ex_output-header-pack_x =   abap_true.
            ENDIF.

            ex_output-header-cgst = REDUCE netwr( INIT val TYPE netwr
                                  FOR wa IN
                                  FILTER #( lt_prcd_elements
                                            USING KEY key
                                            WHERE kschl EQ 'JOCG' )
                                  NEXT val = val + wa-kwert ).

            ex_output-header-igst = REDUCE netwr( INIT val TYPE netwr
                                  FOR wa IN
                                  FILTER #( lt_prcd_elements
                                            USING KEY key
                                            WHERE kschl EQ 'JOIG' )
                                  NEXT val = val + wa-kwert ).

            ex_output-header-sgst = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'JOSG' )
                                   NEXT val = val + wa-kwert ).
*TCS
*            { BOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
            "Populate permissible condition types for calculating TCS in filter internal table
            lt_condtyp_tcs = VALUE #( "( kschl = 'JTCS' )   "Commented by Prashanth.A.B Ticket# 2157 26.07.2021
                                      ( kschl = 'JTC1' )
                                      ( kschl = 'JTC2' )
                                      ( kschl = 'JWTS' ) ).
*            } EOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
            ex_output-header-tcs_val = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
*                                   { BOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
                                   "commented exsting Filter operator since we need to compare
                                   "multiple condition types and OR operator cannot be used
                                   "in combining multiple Filter conditions
*                                   FILTER #( lt_prcd_elements
*                                             USING KEY key
*                                             WHERE kschl EQ 'JTCS' )
                                   FILTER #( lt_prcd_elements IN lt_condtyp_tcs WHERE kschl = kschl )
*                                   } EOC by Akshay Pawar on 26.10.2020 TR RTDK904911(++)
                                   NEXT val = val + wa-kwert ).
*discount
            DATA(lv_zh00) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZH00'  )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_zhb0) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZHB0'  )
                                   NEXT val = val + wa-kwert ).
            ex_output-header-discount = lv_zh00 + lv_zhb0.
*Packing and forwarding charge
            DATA(lv_air) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZAIR'  )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_rod) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZROD'  )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_shp) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZSHP'  )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_trn) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZTRN'  )
                                   NEXT val = val + wa-kwert ).
            "BOC++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
*            ex_output-header-pack_frwd_charge = lv_air + lv_rod + lv_shp + lv_trn.
            DATA(lv_paf) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZPAF'  )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_pf2) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZPF2' )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_pap) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZPAP'  )
                                   NEXT val = val + wa-kwert ).
            ex_output-header-packaging = lv_paf + lv_pap + lv_shp + lv_trn + lv_pf2.
            DATA(lv_sea) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZSEA'  )
                                   NEXT val = val + wa-kwert ).
            DATA(lv_cor) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZCOR'  )
                                   NEXT val = val + wa-kwert ).
            ex_output-header-freight = lv_air + lv_rod + lv_sea + lv_cor.
            DATA(lv_ins) = REDUCE netwr( INIT val TYPE netwr
                                   FOR wa IN
                                   FILTER #( lt_prcd_elements
                                             USING KEY key
                                             WHERE kschl EQ 'ZINS'  )
                                   NEXT val = val + wa-kwert ).
            ex_output-header-insurance = lv_ins.
            "EOC++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
          ENDIF.

*amortization cost
          IF lv_amb_flag EQ abap_true.
            IF line_exists( lt_prcd_elements[ kschl = 'ZAMB' ] ).
              ex_output-header-amb_x = abap_true.
            ENDIF.
            ex_output-header-less_amrt_cost = REDUCE netwr( INIT val TYPE netwr
                                  FOR wa IN
                                  FILTER #( lt_prcd_elements
                                            USING KEY key
                                            WHERE kschl EQ 'ZAMB' )
                                  NEXT val = val + wa-kwert ).


          ENDIF.
        ENDIF.

        SELECT vbeln,
        posnr,
        fkimg,
        vrkme,
        netwr,
        matnr,
        arktx,
        matkl,
        werks,
        aubel,
        aupos FROM vbrp INTO TABLE @DATA(lt_vbrp) WHERE vbeln = @im_vbeln.
        IF sy-subrc EQ 0.
          DELETE lt_vbrp WHERE fkimg IS INITIAL.
        ENDIF.
        IF lt_vbrp[] IS NOT INITIAL.
          SELECT vbeln,
            posnr,
            kdmat FROM vbap INTO TABLE @DATA(lt_vbap)
             FOR ALL ENTRIES IN @lt_vbrp
            WHERE vbeln = @lt_vbrp-aubel
            AND posnr = @lt_vbrp-aupos.
          IF sy-subrc = 0.
            SORT lt_vbap BY vbeln posnr.
          ENDIF.
*select plant adress

          TRY.
              DATA(lv_werks) = lt_vbrp[ 1 ]-werks.

              IF lv_werks IS NOT INITIAL.

                SELECT werks,
                  regio,
                  t001w~adrnr,
                  gstin
                 FROM t001w
                 LEFT OUTER JOIN j_1bbranch ON j_1bbranch~branch = t001w~j_1bbranch
                 INTO TABLE @DATA(lt_t001w)
                 WHERE t001w~werks IN (@lv_werks, @lv_supply_plant)
                   AND j_1bbranch~bukrs = @ls_vbrk-bukrs.

                IF sy-subrc = 0.
                  TRY.
                      APPEND VALUE #( sign = 'I'
                      option = 'EQ'
                      low = lt_t001w[ werks = lv_werks ]-adrnr )
                      TO lt_adrnr_range.
                    CATCH cx_sy_itab_line_not_found.
                  ENDTRY.
                ENDIF.


                DATA(lt_vbrp1) = lt_vbrp.
                SORT lt_vbrp1 BY posnr werks.
                DELETE ADJACENT DUPLICATES FROM lt_vbrp1 COMPARING matnr werks.
                IF lt_vbrp1 IS NOT INITIAL.
                  SELECT matnr,
                         werks,
                    steuc
                    FROM marc INTO TABLE @DATA(lt_marc)
                    FOR ALL ENTRIES IN @lt_vbrp1
                     WHERE matnr = @lt_vbrp1-matnr
                    AND werks = @lt_vbrp1-werks.
                  IF sy-subrc = 0.
*                    SORT lt_marc BY werks matnr.
                  ENDIF.
                ENDIF.
              ENDIF.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.




          CLEAR: lv_sub_total, lv_pack_sub_total.

          DATA(lv_srno) = 1.
          SORT lt_vbrp BY posnr.
          LOOP AT lt_vbrp ASSIGNING FIELD-SYMBOL(<lfs_vbrp>).

            APPEND INITIAL LINE TO ex_output-items ASSIGNING FIELD-SYMBOL(<lfs_items>).
            IF <lfs_items> IS ASSIGNED.
              <lfs_items>-itempos = lv_srno.
              SHIFT <lfs_items>-itempos LEFT DELETING LEADING '0'.
              <lfs_items>-matnr = |{ <lfs_vbrp>-matnr ALPHA = OUT }|.
* get customer material code from sales order
              READ TABLE lt_vbap ASSIGNING FIELD-SYMBOL(<lfs_vbap>) WITH KEY vbeln = <lfs_vbrp>-aubel
                                                                             posnr = <lfs_vbrp>-aupos BINARY SEARCH.
              IF sy-subrc = 0.
                IF <lfs_vbap>-kdmat IS NOT INITIAL.
                  <lfs_items>-matnr = |{ <lfs_vbrp>-matnr ALPHA = OUT }{ cl_abap_char_utilities=>cr_lf }{ <lfs_vbap>-kdmat ALPHA = OUT }|.
                ENDIF.
              ENDIF.

              <lfs_items>-maktx = <lfs_vbrp>-arktx.
              DATA(lv_name) = |{ <lfs_vbrp>-vbeln }{ <lfs_vbrp>-posnr }|.
              CALL FUNCTION 'READ_TEXT'
                EXPORTING
                  client                  = sy-mandt
                  id                      = '0001'
                  language                = sy-langu
                  name                    = CONV tdobname( lv_name )
                  object                  = 'VBBP'
                TABLES
                  lines                   = lt_lines
                EXCEPTIONS
                  id                      = 1
                  language                = 2
                  name                    = 3
                  not_found               = 4
                  object                  = 5
                  reference_check         = 6
                  wrong_access_to_archive = 7.
              IF sy-subrc = 0.
                CLEAR lv_maktx.
                LOOP AT lt_lines ASSIGNING FIELD-SYMBOL(<lfs_line>).
                  lv_maktx = |{ lv_maktx } { <lfs_line>-tdline } |.
                ENDLOOP.
                SHIFT lv_maktx LEFT DELETING LEADING ''.
                IF lv_maktx IS NOT INITIAL.
                  <lfs_items>-maktx = lv_maktx.
                ENDIF.
              ENDIF.

              IF <lfs_vbrp>-aubel IS NOT INITIAL AND lt_vbkd[] IS NOT INITIAL.
                READ TABLE lt_vbkd INTO DATA(ls_vbkd) WITH KEY vbeln = <lfs_vbrp>-aubel BINARY SEARCH.
                IF sy-subrc EQ 0.
                  <lfs_items>-bstkd = ls_vbkd-bstkd.
                ENDIF.
              ENDIF.

              <lfs_items>-qty = <lfs_vbrp>-fkimg.
              <lfs_items>-uom = <lfs_vbrp>-vrkme.

              TRY.
                  <lfs_items>-sac =  lt_marc[ werks = <lfs_vbrp>-werks matnr = <lfs_vbrp>-matnr ]-steuc.
                CATCH cx_sy_itab_line_not_found.
              ENDTRY.

              TRY.


                  DATA(lv_rate) =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'ZR00' kinak = space ]-kbetr.
                  DATA(lv_unit) =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'ZR00' kinak = space ]-kpein.
                  IF lv_unit <> 0.
                    <lfs_items>-rate = lv_rate / lv_unit.
                  ENDIF.
                  <lfs_items>-netwr = lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'ZR00' kinak = space ]-kwert.
                  CLEAR: lv_unit,lv_rate.
                CATCH cx_sy_itab_line_not_found.

              ENDTRY.

              IF <lfs_items>-rate IS INITIAL AND lv_cond_flag EQ 'X'.

                IF lv_rate_flag EQ abap_true.
                  LOOP AT lt_prcd_elements ASSIGNING FIELD-SYMBOL(<fs_prcd3>) WHERE kposn EQ <lfs_vbrp>-posnr AND kschl EQ 'PB00'.
                    lv_chk1 = <fs_prcd3>-kbetr / <fs_prcd3>-kpein.
                    IF lv_chk1 GT <lfs_items>-rate.
                      lv_rate = <fs_prcd3>-kbetr.
                      lv_unit = <fs_prcd3>-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = <fs_prcd3>-kwert.
                    ENDIF.
                    CLEAR lv_chk1.
                  ENDLOOP.
                  CLEAR: lv_unit,lv_rate.
                ELSE.
                  TRY.
                      lv_rate =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PB00' ]-kbetr.
                      lv_unit =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PB00' ]-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PB00' ]-kwert.
                      CLEAR: lv_unit,lv_rate.
                    CATCH cx_sy_itab_line_not_found.
                  ENDTRY.
                ENDIF.



              ENDIF.

              IF <lfs_items>-rate IS INITIAL AND lv_cond_flag EQ 'X'.

                IF lv_rate_flag EQ abap_true.
                  LOOP AT lt_prcd_elements ASSIGNING FIELD-SYMBOL(<fs_prcd4>) WHERE kposn EQ <lfs_vbrp>-posnr AND kschl EQ 'PBXX'.
                    lv_chk1 = <fs_prcd4>-kbetr / <fs_prcd4>-kpein.
                    IF lv_chk1 GT <lfs_items>-rate.
                      lv_rate = <fs_prcd4>-kbetr.
                      lv_unit = <fs_prcd4>-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = <fs_prcd4>-kwert.
                    ENDIF.
                    CLEAR lv_chk1.
                  ENDLOOP.
                  CLEAR: lv_unit,lv_rate.
                ELSE.
                  TRY.
                      lv_rate =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PBXX' ]-kbetr.
                      lv_unit =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PBXX' ]-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PBXX' ]-kwert.
                      CLEAR: lv_unit,lv_rate.
                    CATCH cx_sy_itab_line_not_found.
                  ENDTRY.
                ENDIF.



              ENDIF.




              IF <lfs_items>-rate IS INITIAL.

                IF lv_rate_flag EQ abap_true.
                  LOOP AT lt_prcd_elements ASSIGNING FIELD-SYMBOL(<fs_prcd1>) WHERE kposn EQ <lfs_vbrp>-posnr AND kinak = space AND ( kschl EQ 'PR00' OR kschl EQ 'YR00' ).
                    lv_chk1 = <fs_prcd1>-kbetr / <fs_prcd1>-kpein.
                    IF lv_chk1 GT <lfs_items>-rate.
                      lv_rate = <fs_prcd1>-kbetr.
                      lv_unit = <fs_prcd1>-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = <fs_prcd1>-kwert.
                    ENDIF.
                    CLEAR lv_chk1.
                  ENDLOOP.
                  CLEAR: lv_unit,lv_rate.
                ELSE.
                  TRY.
                      lv_rate =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PR00' ]-kbetr.
                      lv_unit =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PR00' ]-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'PR00' ]-kwert.
                      CLEAR: lv_unit,lv_rate.
                    CATCH cx_sy_itab_line_not_found.
                      TRY .
                          lv_rate =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'YR00' kinak = space ]-kbetr.
                          lv_unit =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'YR00' kinak = space ]-kpein.
                          IF lv_unit <> 0.
                            <lfs_items>-rate = lv_rate / lv_unit.
                          ENDIF.
                          <lfs_items>-netwr = lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'YR00' kinak = space ]-kwert.
                          CLEAR: lv_unit,lv_rate.
                        CATCH cx_sy_itab_line_not_found.

                      ENDTRY.
                  ENDTRY.
                ENDIF.
              ENDIF.
              IF <lfs_items>-rate IS INITIAL.

                IF lv_rate_flag EQ abap_true.
                  LOOP AT lt_prcd_elements ASSIGNING FIELD-SYMBOL(<fs_prcd2>) WHERE kposn EQ <lfs_vbrp>-posnr AND kschl EQ 'P101'.
                    lv_chk1 = <fs_prcd2>-kbetr / <fs_prcd2>-kpein.
                    IF lv_chk1 GT <lfs_items>-rate.
                      lv_rate = <fs_prcd2>-kbetr.
                      lv_unit = <fs_prcd2>-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = <fs_prcd2>-kwert.
                    ENDIF.
                    CLEAR lv_chk1.
                  ENDLOOP.
                  CLEAR: lv_unit,lv_rate.
                ELSE.
                  TRY.
                      lv_rate =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'P101' ]-kbetr.
                      lv_unit =  lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'P101' ]-kpein.
                      IF lv_unit <> 0.
                        <lfs_items>-rate = lv_rate / lv_unit.
                      ENDIF.
                      <lfs_items>-netwr = lt_prcd_elements[ kposn = <lfs_vbrp>-posnr kschl = 'P101' ]-kwert.
                      CLEAR: lv_unit,lv_rate.
                    CATCH cx_sy_itab_line_not_found.
                  ENDTRY.
                ENDIF.
              ENDIF.
              IF <lfs_items>-rate IS INITIAL AND ls_tvfk-fkart EQ 'ZIST' AND <lfs_items>-netwr IS INITIAL .

                LOOP AT lt_prcd_elements ASSIGNING FIELD-SYMBOL(<fs_prcd>).
                  IF <fs_prcd>-kposn EQ <lfs_vbrp>-posnr AND  <fs_prcd>-kbetr NE 0 AND <fs_prcd>-kwert NE 0.
                    lv_rate =  <fs_prcd>-kbetr.
                    lv_unit =  <fs_prcd>-kpein.
                    <lfs_items>-rate = lv_rate / lv_unit.
                    <lfs_items>-netwr = <fs_prcd>-kwert.

                    CLEAR: lv_unit,lv_rate.
                  ENDIF.
                ENDLOOP.
              ENDIF.
            ENDIF.

            "add amoritization cost
            IF lv_amb_flag EQ abap_true.
              READ TABLE lt_prcd_elements
               ASSIGNING FIELD-SYMBOL(<lfs_prcd_value>) WITH KEY kposn = <lfs_vbrp>-posnr
                                                                kschl = 'ZAMB'.
              IF sy-subrc = 0.

                <lfs_items>-amb_cost = <lfs_prcd_value>-kwert.
                <lfs_items>-amb_rate = | { <lfs_prcd_value>-kbetr } % |.
              ENDIF.
            ENDIF.

            IF lv_tax_flag EQ abap_true.

*"add SGST tax


              READ TABLE lt_prcd_elements
               ASSIGNING <lfs_prcd_value> WITH KEY kposn = <lfs_vbrp>-posnr
                                                                kschl = 'JOSG'.
              IF sy-subrc = 0.
                lv_taxes = |{ lv_taxes }SGST@{ <lfs_prcd_value>-kbetr }%{ cl_abap_char_utilities=>cr_lf }|.
              ENDIF.

*"add CGST tax

              READ TABLE lt_prcd_elements
              ASSIGNING <lfs_prcd_value> WITH KEY kposn = <lfs_vbrp>-posnr
                                                               kschl = 'JOCG'.
              IF sy-subrc = 0.
                lv_taxes = |{ lv_taxes }CGST@{ <lfs_prcd_value>-kbetr }%{ cl_abap_char_utilities=>cr_lf }|.
              ENDIF.

*"add IGST Tax
              READ TABLE lt_prcd_elements
              ASSIGNING <lfs_prcd_value> WITH KEY kposn = <lfs_vbrp>-posnr
                                                               kschl = 'JOIG'.
              IF sy-subrc = 0.
                lv_taxes = |{ lv_taxes }IGST@{ <lfs_prcd_value>-kbetr }%{ cl_abap_char_utilities=>cr_lf }|.
              ENDIF.
            ENDIF.


            CONDENSE lv_taxes NO-GAPS.
            DATA(lv_len) = strlen( lv_taxes ).
            IF lv_len NE 0.
              DATA(lv_diff) = lv_len - 2.
              DATA(lv_temp) = lv_taxes(lv_diff).
              <lfs_items>-tax = lv_temp.
            ENDIF.

            CLEAR :lv_taxes,lv_len,lv_diff,lv_temp.

            lv_srno = lv_srno + 1.

            <lfs_items>-pack_rate = <lfs_items>-rate.
            <lfs_items>-pack_netwr = <lfs_items>-netwr.
            lv_pack_sub_total = lv_pack_sub_total + <lfs_items>-pack_netwr.

            IF ls_vbrk-kurrf IS NOT INITIAL AND ls_vbrk-waerk NE 'INR'.
              <lfs_items>-rate = <lfs_items>-rate * ls_vbrk-kurrf.
              <lfs_items>-netwr = <lfs_items>-netwr * ls_vbrk-kurrf.
            ENDIF.

            lv_sub_total = lv_sub_total + <lfs_items>-netwr + <lfs_items>-amb_cost.
          ENDLOOP.

          IF lv_tax_flag EQ abap_true.
*            ex_output-header-sub_tot1 = ex_output-header-pack_frwd_charge + lv_sub_total.  "CHANGE-- - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
            ex_output-header-sub_tot = lv_sub_total.
            IF ex_output-header-discount LT 1.
              ex_output-header-discount = ex_output-header-discount * -1.
            ENDIF.

            ex_output-header-pack_sub_tot = lv_pack_sub_total.
            ex_output-header-pack_discount = ex_output-header-discount.
            ex_output-header-pack_freight = ex_output-header-freight.
            ex_output-header-pack_insurance = ex_output-header-insurance.
            ex_output-header-pack_packaging = ex_output-header-packaging.
            lv_pack_sub_total = lv_pack_sub_total - ex_output-header-pack_discount.
            lv_pack_sub_total = lv_pack_sub_total + ex_output-header-pack_freight + ex_output-header-pack_insurance + ex_output-header-pack_packaging.
            ex_output-header-pack_net_tot = lv_pack_sub_total.

            IF ls_vbrk-kurrf IS NOT INITIAL AND ls_vbrk-waerk NE 'INR'.
              ex_output-header-discount = ex_output-header-discount * ls_vbrk-kurrf.
              ex_output-header-freight = ex_output-header-freight * ls_vbrk-kurrf.
              ex_output-header-packaging = ex_output-header-packaging * ls_vbrk-kurrf.
              ex_output-header-insurance = ex_output-header-insurance * ls_vbrk-kurrf.
              ex_output-header-less_amrt_cost = ex_output-header-less_amrt_cost * ls_vbrk-kurrf.
              ex_output-header-tcs_val = ex_output-header-tcs_val * ls_vbrk-kurrf.
              ex_output-header-cgst = ex_output-header-cgst * ls_vbrk-kurrf.
              ex_output-header-sgst = ex_output-header-sgst * ls_vbrk-kurrf.
              ex_output-header-igst = ex_output-header-igst * ls_vbrk-kurrf.
            ENDIF.
            lv_sub_total = lv_sub_total - ex_output-header-discount.
            ex_output-header-sub_tot1 = ex_output-header-pack_frwd_charge + lv_sub_total + ex_output-header-freight + ex_output-header-packaging + ex_output-header-insurance. "CHANGE++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
            ex_output-header-sub_tot2 = ex_output-header-sub_tot1 + ex_output-header-cgst + ex_output-header-sgst + ex_output-header-igst.
            ex_output-header-net_tot =  ex_output-header-sub_tot2 - ex_output-header-less_amrt_cost.
            ex_output-header-gross_tot =  ex_output-header-net_tot + ex_output-header-tcs_val.

            CLEAR : lv_sub_total, lv_pack_sub_total,lv_tax_total.

            lv_tax_total = ex_output-header-cgst + ex_output-header-sgst + ex_output-header-igst + ex_output-header-tcs_val.
          ELSE.
            ex_output-header-net_tot = lv_sub_total.
          ENDIF.

          IF gv_fkart EQ 'ZFX'.
            lv_waers = 'INR'.
          ELSE.
            lv_waers = ex_output-header-waers.
          ENDIF.

          IF ex_output-header-gross_tot <> 0.

            me->spell_amount(
            EXPORTING
              im_amount = ex_output-header-gross_tot
              im_currency   = lv_waers
            IMPORTING
             ex_amt_in_wrds = ex_output-header-amt_in_wrds ).

          ELSEIF ex_output-header-net_tot <> 0.

            me->spell_amount(
            EXPORTING
              im_amount = ex_output-header-net_tot
              im_currency   = lv_waers
            IMPORTING
             ex_amt_in_wrds = ex_output-header-amt_in_wrds ).

          ENDIF.

          IF ex_output-header-pack_net_tot <> 0.

            me->spell_amount(
            EXPORTING
              im_amount = ex_output-header-pack_net_tot
              im_currency   = ex_output-header-waers
            IMPORTING
             ex_amt_in_wrds = ex_output-header-pack_amt_in_wrds )..

          ENDIF.

          IF gv_fkart EQ 'ZFX'.
            ex_output-header-txt_amt_in_wrds = TEXT-024.
            REPLACE FIRST OCCURRENCE OF '&1' IN ex_output-header-txt_amt_in_wrds WITH ex_output-header-waers.
          ENDIF.

          IF lv_tax_total <> 0.

            me->spell_amount(
              EXPORTING
                im_amount     = lv_tax_total
                im_currency   = ex_output-header-waers
              IMPORTING
               ex_amt_in_wrds = ex_output-header-tax_amt_in_wrds ).

          ENDIF.
*get po from salesorg
          TRY .
              DATA(lv_sord) = lt_vbrp[ 1 ]-aubel.
              SELECT SINGLE bstkd bstdk
                FROM vbkd
                INTO (ex_output-header-po_no, ex_output-header-po_date )
                WHERE vbeln = lv_sord.
              IF sy-subrc = 0.
*                SELECT SINGLE auart,erdat FROM vbak INTO ( @lv_auart, @ex_output-header-po_date )
*                WHERE vbeln = @lv_sord.
                SELECT SINGLE auart FROM vbak INTO lv_auart
                  WHERE vbeln = lv_sord.
              ENDIF.
***************              Added By  Sopan Thombre on 27.05.2019 ************
              SELECT SINGLE vbeln erdat
                FROM vbak
                INTO (ex_output-header-so_num, ex_output-header-so_date )
                WHERE vbeln = lv_sord.
****************                EOC *****************
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.
        ENDIF.

*Material Document
        IF gv_fkart = 'ZSN'.
          READ TABLE lt_docflow ASSIGNING <lfs_docflow> WITH KEY  vbtyp_n = '2'.
          IF sy-subrc EQ 0.
            SELECT SINGLE bktxt FROM mkpf INTO ex_pack-header-po_no
              WHERE mblnr = <lfs_docflow>-docnum.
            IF sy-subrc EQ 0.
              ex_output-header-po_no = ex_pack-header-po_no.
            ENDIF.
          ENDIF.
        ENDIF.

        IF ls_vbrk-bukrs IS NOT INITIAL.

          me->get_company_details(
          EXPORTING
            im_bukrs = ls_vbrk-bukrs
          IMPORTING
            ex_company = DATA(ls_company_data) ).
          ex_output-header-company = ls_company_data.

          SELECT party,paval
            FROM t001z
            INTO TABLE @DATA(lt_t001z)
            WHERE bukrs = @ls_vbrk-bukrs
              AND ( party = 'J_1I02' OR party = 'CIN' ).

        ENDIF.
        IF ls_vbrk-kunag IS NOT INITIAL OR ls_vbrk-kunrg IS NOT INITIAL.
          DATA: lt_adrnr_range1 TYPE RANGE OF adrnr.
          SELECT kna1~kunnr,
                  land1,
                  name1,
                  name2,
                  regio,
                  adrnr,
                  stcd3,
                  j_1ipanno AS pan
                  FROM kna1
                  INTO TABLE @DATA(lt_kna1)
                  WHERE kna1~kunnr = @ls_vbrk-kunag
                   OR kna1~kunnr = @ls_vbrk-kunrg.


          IF sy-subrc = 0.
            SORT lt_kna1 BY kunnr.
            lt_adrnr_range1 = VALUE #( FOR ls_kna1 IN lt_kna1 (
                             low = ls_kna1-adrnr
                             sign = 'I'
                             option = 'EQ' ) ).

            APPEND LINES OF lt_adrnr_range1 TO lt_adrnr_range.

          ENDIF.

        ENDIF.

        IF lt_adrnr_range IS NOT INITIAL.
          me->get_adress_data(
          EXPORTING
            im_adrnr_range = lt_adrnr_range
            IMPORTING
              ex_adrc_tab = DATA(lt_adrc) ).

*pass country address
          READ TABLE lt_adrc ASSIGNING FIELD-SYMBOL(<lfs_adrc>)
           WITH KEY addrnumber = ex_output-header-company-adrnr BINARY SEARCH.

          IF sy-subrc EQ 0.
*company registered address
            DATA(lv_regi_addr) = COND #( WHEN <lfs_adrc>-street IS NOT INITIAL THEN | { <lfs_adrc>-street }| ).
            IF lv_regi_addr IS INITIAL.
              lv_regi_addr = COND #( WHEN <lfs_adrc>-str_suppl1 IS NOT INITIAL THEN | { <lfs_adrc>-str_suppl1 }| ).
            ELSE.
              lv_regi_addr = lv_regi_addr && COND #( WHEN <lfs_adrc>-str_suppl1 IS NOT INITIAL THEN |, { <lfs_adrc>-str_suppl1 }| ).
            ENDIF.
            IF lv_regi_addr IS INITIAL.
              lv_regi_addr = COND #( WHEN <lfs_adrc>-str_suppl2 IS NOT INITIAL THEN | { <lfs_adrc>-str_suppl2 }| ).
            ELSE.
              lv_regi_addr = lv_regi_addr && COND #( WHEN <lfs_adrc>-str_suppl2 IS NOT INITIAL THEN |, { <lfs_adrc>-str_suppl2 }| ).
            ENDIF.
            lv_regi_addr = lv_regi_addr && COND #( WHEN <lfs_adrc>-str_suppl3 IS NOT INITIAL THEN |, { <lfs_adrc>-str_suppl3 }| ).
            lv_regi_addr = lv_regi_addr && COND #( WHEN <lfs_adrc>-location IS NOT INITIAL THEN |, { <lfs_adrc>-location }| ).
            lv_regi_addr = lv_regi_addr && COND #( WHEN <lfs_adrc>-city1 IS NOT INITIAL THEN |, { <lfs_adrc>-city1 }| ).
            lv_regi_addr = lv_regi_addr && COND #( WHEN <lfs_adrc>-city2 IS NOT INITIAL THEN |, { <lfs_adrc>-city2 }| ).

            ex_output-header-company-reg_addr = |{ lv_regi_addr }, { <lfs_adrc>-bezei } - { <lfs_adrc>-post_code1 }|.
            ex_output-header-company-url = TEXT-005.
            SELECT SINGLE smtp_addr FROM adr6
              INTO  ex_output-header-company-email WHERE addrnumber = ex_output-header-company-adrnr.
          ENDIF.
          TRY .
              READ TABLE lt_adrc ASSIGNING <lfs_adrc> WITH KEY addrnumber = lt_t001w[ werks = lv_werks ]-adrnr.
              IF sy-subrc EQ 0.
                ex_output-header-company-butxt = | { <lfs_adrc>-name1 } { <lfs_adrc>-name2 } |.
                "-- Fill Company factory addreess from Plant Address
                DATA(lv_fact_addr) = COND #( WHEN <lfs_adrc>-street IS NOT INITIAL THEN | { <lfs_adrc>-street }| ).
                lv_fact_addr = lv_fact_addr && COND #( WHEN <lfs_adrc>-str_suppl3 IS NOT INITIAL THEN |, { <lfs_adrc>-str_suppl3 }| ).
                lv_fact_addr = lv_fact_addr && COND #( WHEN <lfs_adrc>-location IS NOT INITIAL THEN |, { <lfs_adrc>-location }| ).
                lv_fact_addr = lv_fact_addr && COND #( WHEN <lfs_adrc>-city1 IS NOT INITIAL THEN |, { <lfs_adrc>-city1 }| ).
                lv_fact_addr = lv_fact_addr && COND #( WHEN <lfs_adrc>-city2 IS NOT INITIAL THEN |, { <lfs_adrc>-city2 }| ).

                ex_output-header-company-factory_addr = |{ lv_fact_addr }, { <lfs_adrc>-bezei } - { <lfs_adrc>-post_code1 }|.
                ex_output-header-company-phone = <lfs_adrc>-tel_number.
                ex_output-header-company-fax =  <lfs_adrc>-fax_number.
                ex_output-header-plant_country = <lfs_adrc>-landx.
              ENDIF.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.

          "-- Fill Company Code CIN,PAN.
          TRY .
              ex_output-header-company-cin = lt_t001z[ party = 'CIN' ]-paval.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.

          TRY .
              ex_output-header-company-pan =  lt_t001z[ party = 'J_1I02' ]-paval.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.

          "-- Fill GSTIN
          TRY .
              ex_output-header-company-gstin = lt_t001w[ werks = ls_vbrk-bupla ]-gstin.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.

*Pass consignee/Ship to addresss

          READ TABLE lt_kna1 ASSIGNING FIELD-SYMBOL(<lfs_kna1>) WITH KEY kunnr = ls_vbrk-kunrg BINARY SEARCH.
          IF sy-subrc = 0.
            READ TABLE lt_adrc ASSIGNING <lfs_adrc> WITH KEY addrnumber = <lfs_kna1>-adrnr BINARY SEARCH.
            IF sy-subrc EQ 0.
              ex_output-header-consignee-kunnr = <lfs_kna1>-kunnr.  "INSERT++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
*              ex_output-header-consignee-name1 = <lfs_adrc>-name1.
              ex_output-header-consignee-name1 = |{ <lfs_adrc>-name1 } { <lfs_adrc>-name2 }|.
              ex_output-header-consignee-street = <lfs_adrc>-street.
              ex_output-header-consignee-house_num1 = <lfs_adrc>-house_num1.
              ex_output-header-consignee-str_suppl3 = <lfs_adrc>-str_suppl3.
              ex_output-header-consignee-city1 = <lfs_adrc>-city1.
              ex_output-header-consignee-city2 = <lfs_adrc>-city2.
              ex_output-header-consignee-location = <lfs_adrc>-location.
              ex_output-header-cust_country = <lfs_adrc>-landx.
              ex_output-header-consignee-post_code1 = COND #( WHEN <lfs_adrc>-city1 IS NOT INITIAL THEN | { <lfs_adrc>-city1 }| ).

              ex_output-header-consignee-post_code1  = ex_output-header-consignee-post_code1 &&
                                                       COND #( WHEN <lfs_adrc>-city2 IS NOT INITIAL THEN | { <lfs_adrc>-city2 }| ).
              ex_output-header-consignee-post_code1 =  ex_output-header-consignee-post_code1 &&
                                                       COND #( WHEN <lfs_adrc>-post_code1 IS NOT INITIAL THEN | - { <lfs_adrc>-post_code1 }| ).
              SHIFT ex_output-header-consignee-post_code1 LEFT DELETING LEADING space.
*              ex_output-header-consignee-post_code1 = <lfs_adrc>-post_code1.
              ex_output-header-consignee-state = |{ '[' }{ <lfs_kna1>-regio }{ ']' } { <lfs_adrc>-bezei }{ ',' }{ <lfs_adrc>-landx } |.
              ex_output-header-consignee-pan = <lfs_kna1>-pan.
              ex_output-header-consignee-gstin = <lfs_kna1>-stcd3.
              IF gv_fkart = 'ZIST'.
                ex_output-header-consignee-gstin = ex_output-header-company-gstin.
              ENDIF.
            ENDIF.
          ENDIF.

*Pass Buyer/soldto addresss

          READ TABLE lt_kna1 ASSIGNING <lfs_kna1> WITH KEY kunnr = ls_vbrk-kunag BINARY SEARCH.
          IF sy-subrc = 0.
            READ TABLE lt_adrc ASSIGNING <lfs_adrc> WITH KEY addrnumber = <lfs_kna1>-adrnr BINARY SEARCH.
            IF sy-subrc EQ 0.
              ex_output-header-buyer-kunnr = <lfs_kna1>-kunnr.  "INSERT++ - ANKIT - 30/04/2019 - INVOICE FORM LAYOUT CHANGES
*              ex_output-header-buyer-name1 = <lfs_adrc>-name1.
              ex_output-header-buyer-name1 = |{ <lfs_adrc>-name1 } { <lfs_adrc>-name2 }|.
              ex_output-header-buyer-street = <lfs_adrc>-street.
              ex_output-header-buyer-house_num1 = <lfs_adrc>-house_num1.
              ex_output-header-buyer-str_suppl3 = <lfs_adrc>-str_suppl3.
              ex_output-header-buyer-city1 = <lfs_adrc>-city1.
              ex_output-header-buyer-city2 = <lfs_adrc>-city2.
*              ex_output-header-cust_country = <lfs_adrc>-landx.
              ex_output-header-buyer-location = <lfs_adrc>-location.
              ex_output-header-buyer-post_code1 = COND #( WHEN <lfs_adrc>-city1 IS NOT INITIAL THEN | { <lfs_adrc>-city1 }| ).

              ex_output-header-buyer-post_code1  = ex_output-header-buyer-post_code1 &&
                                                       COND #( WHEN <lfs_adrc>-city2 IS NOT INITIAL THEN | { <lfs_adrc>-city2 }| ).
              ex_output-header-buyer-post_code1 =  ex_output-header-buyer-post_code1 &&
                                                       COND #( WHEN <lfs_adrc>-post_code1 IS NOT INITIAL THEN | - { <lfs_adrc>-post_code1 }| ).
              SHIFT ex_output-header-buyer-post_code1 LEFT DELETING LEADING space.
*              ex_output-header-buyer-post_code1 = <lfs_adrc>-post_code1.
              ex_output-header-buyer-state = |{ '[' }{ <lfs_kna1>-regio }{ ']' } { <lfs_adrc>-bezei }{ ',' }{ <lfs_adrc>-landx } |.
              ex_output-header-buyer-pan = <lfs_kna1>-pan.
              ex_output-header-buyer-gstin = <lfs_kna1>-stcd3.
              ex_output-header-buyer-place_suppl  = ex_output-header-buyer-state.
            ENDIF.
          ENDIF.
        ENDIF.

      ENDIF.


      CALL FUNCTION 'READ_TEXT'
        EXPORTING
          client                  = sy-mandt
          id                      = 'Z001'
          language                = sy-langu
          name                    = CONV tdobname( im_vbeln )
          object                  = 'VBBK'
        TABLES
          lines                   = lt_lines
        EXCEPTIONS
          id                      = 1
          language                = 2
          name                    = 3
          not_found               = 4
          object                  = 5
          reference_check         = 6
          wrong_access_to_archive = 7
          OTHERS                  = 8.
      IF sy-subrc = 0.
        TRY.
            ex_output-header-depatched_th = lt_lines[ 1 ]-tdline.
          CATCH cx_sy_itab_line_not_found.
        ENDTRY.
      ENDIF.

*destination
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
          client                  = sy-mandt
          id                      = 'Z002'
          language                = sy-langu
          name                    = CONV tdobname( im_vbeln )
          object                  = 'VBBK'
        TABLES
          lines                   = lt_lines
        EXCEPTIONS
          id                      = 1
          language                = 2
          name                    = 3
          not_found               = 4
          object                  = 5
          reference_check         = 6
          wrong_access_to_archive = 7
          OTHERS                  = 8.
      IF sy-subrc = 0.
        TRY.
            ex_output-header-destination = lt_lines[ 1 ]-tdline.
          CATCH cx_sy_itab_line_not_found.
        ENDTRY.
      ENDIF.
*Vehicle no
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
          client                  = sy-mandt
          id                      = 'Z003'
          language                = sy-langu
          name                    = CONV tdobname( im_vbeln )
          object                  = 'VBBK'
        TABLES
          lines                   = lt_lines
        EXCEPTIONS
          id                      = 1
          language                = 2
          name                    = 3
          not_found               = 4
          object                  = 5
          reference_check         = 6
          wrong_access_to_archive = 7
          OTHERS                  = 8.
      IF sy-subrc = 0.
        TRY.
            ex_output-header-veh_no = lt_lines[ 1 ]-tdline.
          CATCH cx_sy_itab_line_not_found.
        ENDTRY.
      ENDIF.
    ENDIF.

*LR no
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z004'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      TRY.
          ex_output-header-lr_no = lt_lines[ 1 ]-tdline.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.
    ENDIF.
* Eway bill no
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z005'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      TRY.
          ex_output-header-ewaybill_no = lt_lines[ 1 ]-tdline.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.
    ENDIF.

*Vendor code
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z000'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      TRY.
          ex_output-header-vendor_code = lt_lines[ 1 ]-tdline.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.
    ENDIF.

*Remarks
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z006'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.
        ex_output-header-remarks = | { ex_output-header-remarks } { <lfs_line>-tdline } |.
        CONDENSE ex_output-header-remarks.
      ENDLOOP.
    ENDIF.

*validity
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z007'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-validity = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-validity } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

*nature of process
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z008'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-nature_of_proc = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-nature_of_proc } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

*******************   Begin Of Code  By Sopan Thombre on 28.05.2019 *********************
*** Exportes Ref ***
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z014'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-exporters_ref = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-exporters_ref } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

******* Vessel / Flight No
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z015'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-flight_no = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-flight_no } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

***** Port Of Loading

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z016'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-port_of_loading = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-port_of_loading } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

****** Port Of Discharge

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z017'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-port_of_discharge = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-port_of_discharge } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

****** Final Destination.

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z018'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-final_destination = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-final_destination } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

******* Freight.

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z019'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-freight_text = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-freight_text } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.

****** Packaging Detail.


    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        client                  = sy-mandt
        id                      = 'Z020'
        language                = sy-langu
        name                    = CONV tdobname( im_vbeln )
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.
    IF sy-subrc = 0.
      LOOP AT lt_lines ASSIGNING <lfs_line>.

        ex_output-header-packaging_detail = COND #( WHEN sy-tabix EQ '1' THEN |{ <lfs_line>-tdline }|
                                     ELSE |{ ex_output-header-packaging_detail } { <lfs_line>-tdline }| ).
      ENDLOOP.
    ENDIF.
************************** END OF CODE *********************************************************
    IF lv_auart EQ 'ZEX'.
      ex_output-header-gst_act_text = |{ TEXT-018 } { TEXT-019 }| .

    ELSE.
      IF ls_vbrk-fkart EQ 'F1' OR ls_vbrk-fkart EQ 'F2' OR ls_vbrk-fkart EQ 'ZGST'.
        ex_output-header-gst_act_text = TEXT-017.
      ELSEIF ls_vbrk-fkart EQ 'G2' OR ls_vbrk-fkart EQ 'RE' OR ls_vbrk-fkart EQ 'L2'.
        ex_output-header-gst_act_text = TEXT-020.
      ELSEIF ls_vbrk-fkart EQ 'ZSN' OR ls_vbrk-fkart EQ 'F8' OR ls_vbrk-fkart EQ 'ZFSP' OR ls_vbrk-fkart EQ 'ZIST'.
        ex_output-header-gst_act_text = TEXT-021.
      ENDIF.
    ENDIF.

*Begin Insert ZK
    DATA(lt_lips_temp) = lt_lips[].
    LOOP AT lt_lips ASSIGNING FIELD-SYMBOL(<lfs_lips>) WHERE lfimg IS NOT INITIAL.

      APPEND INITIAL LINE TO ex_pack-items ASSIGNING FIELD-SYMBOL(<lfs_pack>).
      IF <lfs_pack> IS ASSIGNED.
        DATA(lv_sno) = <lfs_pack>-s_no.
        <lfs_pack>-s_no = lv_sno + 1.
        CONDENSE <lfs_pack>-s_no.
        <lfs_pack>-matnr = <lfs_lips>-matnr.
        <lfs_pack>-qty  = <lfs_lips>-lfimg.
        <lfs_pack>-vbeln_vl = <lfs_lips>-vbeln.

        READ TABLE lt_makt ASSIGNING FIELD-SYMBOL(<lfs_makt>) WITH KEY matnr = <lfs_lips>-matnr.
        IF sy-subrc EQ 0.
          <lfs_pack>-maktx = <lfs_makt>-maktx.
        ENDIF.

        IF <lfs_lips>-posnr+0(1) EQ '9'.
          READ TABLE lt_lips ASSIGNING FIELD-SYMBOL(<lfs_lips_t>) WITH KEY matnr = <lfs_lips>-matnr vbeln = <lfs_lips>-vbeln.
          IF sy-subrc EQ 0.
            DATA(lv_tdobname) = |{ <lfs_lips_t>-vbeln }{ <lfs_lips_t>-posnr }|.
          ENDIF.
        ELSE.
          lv_tdobname = |{ <lfs_lips>-vbeln }{ <lfs_lips>-posnr }|.
        ENDIF.

*Case No.
        CLEAR lt_lines.
        CALL FUNCTION 'READ_TEXT'
          EXPORTING
            client                  = sy-mandt
            id                      = 'Z002'
            language                = sy-langu
            name                    = CONV tdobname( lv_tdobname )
            object                  = 'VBBP'
          TABLES
            lines                   = lt_lines
          EXCEPTIONS
            id                      = 1
            language                = 2
            name                    = 3
            not_found               = 4
            object                  = 5
            reference_check         = 6
            wrong_access_to_archive = 7
            OTHERS                  = 8.
        IF sy-subrc = 0.
          LOOP AT lt_lines ASSIGNING <lfs_line>.
            <lfs_pack>-case_no = |{ <lfs_pack>-case_no } , { <lfs_line>-tdline }|.
            CONDENSE <lfs_pack>-case_no.
          ENDLOOP.
        ENDIF.

*Net Wt.
        CLEAR lt_lines.
        CALL FUNCTION 'READ_TEXT'
          EXPORTING
            client                  = sy-mandt
            id                      = 'Z003'
            language                = sy-langu
            name                    = CONV tdobname( lv_tdobname )
            object                  = 'VBBP'
          TABLES
            lines                   = lt_lines
          EXCEPTIONS
            id                      = 1
            language                = 2
            name                    = 3
            not_found               = 4
            object                  = 5
            reference_check         = 6
            wrong_access_to_archive = 7
            OTHERS                  = 8.
        IF sy-subrc = 0.
          LOOP AT lt_lines ASSIGNING <lfs_line>.
            <lfs_pack>-mat_net_wt = <lfs_line>-tdline.
          ENDLOOP.
        ENDIF.

*Gross Wt.
        CLEAR lt_lines.
        CALL FUNCTION 'READ_TEXT'
          EXPORTING
            client                  = sy-mandt
            id                      = 'Z004'
            language                = sy-langu
            name                    = CONV tdobname( lv_tdobname )
            object                  = 'VBBP'
          TABLES
            lines                   = lt_lines
          EXCEPTIONS
            id                      = 1
            language                = 2
            name                    = 3
            not_found               = 4
            object                  = 5
            reference_check         = 6
            wrong_access_to_archive = 7
            OTHERS                  = 8.
        IF sy-subrc = 0.
          LOOP AT lt_lines ASSIGNING <lfs_line>.
            <lfs_pack>-mat_gross_wt = <lfs_line>-tdline.
          ENDLOOP.
        ENDIF.

*Dimension.
        CLEAR lt_lines.
        CALL FUNCTION 'READ_TEXT'
          EXPORTING
            client                  = sy-mandt
            id                      = 'Z005'
            language                = sy-langu
            name                    = CONV tdobname( lv_tdobname )
            object                  = 'VBBP'
          TABLES
            lines                   = lt_lines
          EXCEPTIONS
            id                      = 1
            language                = 2
            name                    = 3
            not_found               = 4
            object                  = 5
            reference_check         = 6
            wrong_access_to_archive = 7
            OTHERS                  = 8.
        IF sy-subrc = 0.
          LOOP AT lt_lines ASSIGNING <lfs_line>.
            <lfs_pack>-dimension = |{ <lfs_pack>-dimension } , { <lfs_line>-tdline }|.
            CONDENSE <lfs_pack>-dimension.
          ENDLOOP.
        ENDIF.

      ENDIF.
    ENDLOOP.
    CLEAR : lv_sno, lv_tdobname, lt_lips, lt_makt, lv_so, lv_bstkd, lv_kunnr, lv_name1.
*End Insert ZK
  ENDMETHOD.
  METHOD get_company_details.
    CLEAR ex_company.
    IF im_bukrs IS NOT INITIAL.
      SELECT SINGLE bukrs,
             butxt,
             adrnr
        FROM t001
        INTO @DATA(ls_t001)
        WHERE bukrs = @im_bukrs.
      IF sy-subrc = 0.
        ex_company-adrnr = ls_t001-adrnr.
        ex_company-bukrs = ls_t001-bukrs.
        ex_company-butxt = ls_t001-butxt.

        APPEND VALUE #( low = ls_t001-adrnr
                        sign = 'I'
                        option = 'EQ' ) TO lt_adrnr_range.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD get_adress_data.

    SELECT addrnumber,
      name1,
      name2,
      name_co,
      city1,
      city2,
      post_code1,
      street,
      house_num1,
      str_suppl1,
      str_suppl2,
      str_suppl3,
      location,
      country,
      region,
      tel_number,
      fax_number
  FROM adrc INTO TABLE @DATA(lt_adrc)
       WHERE addrnumber IN @im_adrnr_range.
    IF sy-subrc = 0.
      SELECT land1,landx
        FROM t005t INTO TABLE @DATA(lt_t005t)
        FOR ALL ENTRIES IN @lt_adrc
        WHERE land1 = @lt_adrc-country
        AND spras = @sy-langu.
      IF sy-subrc = 0.
        SORT lt_t005t BY land1.
      ENDIF.
      SELECT land1,bland,bezei
        FROM t005u INTO TABLE @DATA(lt_t005u)
        FOR ALL ENTRIES IN @lt_adrc
        WHERE land1 = @lt_adrc-country
        AND  bland =  @lt_adrc-region
        AND spras = @sy-langu.
      IF sy-subrc = 0.
        SORT lt_t005u BY land1 bland.
      ENDIF.
      CLEAR ex_adrc_tab.
      SORT lt_adrc BY addrnumber.
      LOOP AT lt_adrc INTO DATA(ls_adrc).

        READ TABLE lt_t005t INTO DATA(ls_t005t) WITH KEY land1 = ls_adrc-country BINARY SEARCH.
        READ TABLE lt_t005u INTO DATA(ls_t005u) WITH KEY land1 = ls_adrc-country bland = ls_adrc-region BINARY SEARCH.


        APPEND VALUE #(
                       addrnumber = ls_adrc-addrnumber
                       name1      = ls_adrc-name1
                       name2      = ls_adrc-name2
                       name_co    = ls_adrc-name_co
                       city1      = ls_adrc-city1
                       city2      = ls_adrc-city2
                       post_code1 = ls_adrc-post_code1
                       street     = ls_adrc-street
                       house_num1 = ls_adrc-house_num1
                       str_suppl1 = ls_adrc-str_suppl1
                       str_suppl2 = ls_adrc-str_suppl2
                       str_suppl3 = ls_adrc-str_suppl3
                       location   = ls_adrc-location
                       country    = ls_adrc-country
                       landx      = ls_t005t-landx
                       region     = ls_adrc-region
                       bezei      = ls_t005u-bezei
                       tel_number = ls_adrc-tel_number
                       fax_number = ls_adrc-fax_number ) TO ex_adrc_tab.
        CLEAR: ls_adrc,ls_t005t,ls_t005u.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.
  METHOD spell_amount.
    DATA: lv_amt         TYPE  pc207-betrg,
          ls_spell       TYPE spell,
          lv_spell(1000) TYPE c.
    CLEAR ex_amt_in_wrds.
    IF im_amount IS NOT INITIAL.
      lv_amt = im_amount.
      IF im_currency EQ 'INR'.
        CALL FUNCTION 'HR_IN_CHG_INR_WRDS'
          EXPORTING
            amt_in_num         = lv_amt
          IMPORTING
            amt_in_words       = lv_spell
          EXCEPTIONS
            data_type_mismatch = 1
            OTHERS             = 2.
        IF sy-subrc = 0.
          ex_amt_in_wrds = |{ lv_spell } ONLY|.
        ENDIF.
      ELSE.
        CALL FUNCTION 'SPELL_AMOUNT'
          EXPORTING
            amount    = lv_amt
            currency  = im_currency
            language  = sy-langu
          IMPORTING
            in_words  = ls_spell
          EXCEPTIONS
            not_found = 1
            too_large = 2
            OTHERS    = 3.
        IF sy-subrc EQ 0.
          IF ls_spell-decimal IS NOT INITIAL.
            ex_amt_in_wrds = ls_spell-word && | AND | && ls_spell-decword && ' ONLY'.
          ELSE.
            ex_amt_in_wrds = ls_spell-word && ' ONLY'.
          ENDIF.
        ENDIF.
      ENDIF.
      CALL FUNCTION 'FI_CONVERT_FIRSTCHARS_TOUPPER'
        EXPORTING
          input_string  = ex_amt_in_wrds
        IMPORTING
          output_string = ex_amt_in_wrds.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
