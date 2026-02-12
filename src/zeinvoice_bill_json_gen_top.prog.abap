*&---------------------------------------------------------------------*
*&  Include           ZEINVOICE_BILL_JSON_GEN_TOP
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B, Aliter Solutions, Mumbai.
*&---------------------------------------------------------------------*

TABLES: vbrk, vbrp, konv.
TYPE-POOLS: abap, vrm. " Use type group VRM for list
TYPES:
  BEGIN OF ty_mara,
    matnr TYPE matnr,
    mtart TYPE mtart,
    bismt TYPE bismt,
  END OF ty_mara,

  BEGIN OF ty_mbew,
    matnr TYPE matnr,
    bwkey TYPE bwkey, "Plant
    stprs TYPE stprs, "Price of Matnr
  END OF ty_mbew,

  BEGIN OF ty_knvp,
    kunnr	TYPE kunnr, "Customer Number
    vkorg	TYPE vkorg,	       "Sales Organization
    vtweg	TYPE vtweg,	       "Distribution Channel
    spart	TYPE spart,	       "Division
    parvw	TYPE parvw,	       "Partner Function
    parza	TYPE parza,	       "Partner counter
    kunn2	TYPE kunn2,	       "Customer number of business partner
  END OF ty_knvp,

  BEGIN OF ty_kna1,
    kunnr	TYPE kunnr,       "Customer Number
    land1	TYPE land1_gp,    "Country Key
    name1	TYPE name1_gp,    "Name 1
    name2	TYPE name2_gp,    "Name 2
    ort01	TYPE ort01_gp,    "City
    pstlz	TYPE pstlz,       "Postal Code
    regio	TYPE regio,       "Region (State, Province, County)
    adrnr	TYPE adrnr,       "Address No to fetch from recs from ADRC Table
    stcd3 TYPE stcd3,
  END OF ty_kna1,

  BEGIN OF ty_konv,
    knumv	TYPE knumv,   "Number of the document condition
    kposn	TYPE kposn,	         "Condition item number
    stunr	TYPE stunr,	         "Step number
    zaehk	TYPE dzaehk,  "Condition counter
    kappl	TYPE kappl,	         "Application
    kschl	TYPE kscha,	         "Condition type
    kdatu	TYPE kdatu,	         "Condition pricing date
    krech	TYPE krech,	         "Calculation type for condition
    kawrt	TYPE kawrt,	         "Condition base value
    kbetr	TYPE kbetr,	         "Rate (condition amount or percentage)
    waers	TYPE waers,	         "Currency Key
    kvsl1	TYPE kvsl1,
    kwert TYPE kwert,   "Account key
  END OF ty_konv,

  BEGIN OF ty_prcd,
    knumv TYPE prcd_elements-knumv,
    knumh TYPE prcd_elements-knumh,
    kschl TYPE prcd_elements-kschl,
    kposn TYPE prcd_elements-kposn,
    kbetr TYPE prcd_elements-kbetr,
    kwert TYPE prcd_elements-kwert,
    waers TYPE prcd_elements-waers,
    kvsl1 TYPE prcd_elements-kvsl1,
    mwsk1 TYPE prcd_elements-mwsk1,
    sakn1 TYPE prcd_elements-sakn1,
  END OF ty_prcd,

  BEGIN OF ty_adrc,
    addrnumber TYPE ad_addrnum,   "Address number
    date_from	 TYPE ad_date_fr,   "Valid-from date
    nation     TYPE ad_nation,    "Version ID for International Addresses
    date_to	   TYPE ad_date_to,   "Valid-to date
    title	     TYPE ad_title,     "Form-of-Address Key
    name1	     TYPE ad_name1,     "Name 1
    name2	     TYPE ad_name2,     "Name 2
    name3	     TYPE ad_name3,     "Name 3
    name4	     TYPE ad_name4,     "Name 4
    city1	     TYPE ad_city1,     "City 1
    city2	     TYPE ad_city2,     "City 2
    post_code1 TYPE ad_pstcd1,    "Postal Code 1
    post_code2 TYPE ad_pstcd1,    "Postal Code 2
    street     TYPE ad_street,    "Street,
    house_num1 TYPE ad_hsnm1,     "House Number 1
    str_suppl3 TYPE ad_strspp3,
    location   TYPE ad_lctn,      "Location or Street 5
    building   TYPE ad_bldng,     "Building (Number or Code)
    floor      TYPE ad_floor,     "Floor in building
    roomnumber TYPE ad_roomnum,   "Room or Appartment Number
    country    TYPE land1,        "Country
    region     TYPE regio,        "Region (State, Province, County)
    tel_number TYPE ad_tlnmbr1,   "First telephone no.: dialling code+number
    flagcomm6  TYPE ad_flgcm06,   "E-Mail
  END OF ty_adrc,

  BEGIN OF ty_t005t,    "For Country code
    spras	TYPE spras,	         "Language Key
    land1	TYPE land1,	         "Country Key
    landx	TYPE landx,	         "Country Name
  END OF ty_t005t,

  BEGIN OF ty_tvko,
    vkorg TYPE vkorg,
    adrnr TYPE adrnr,
  END OF ty_tvko,

  BEGIN OF ty_adr6,
    addrnumber TYPE ad_addrnum,
    persnumber TYPE ad_persnum,
    date_from	 TYPE ad_date_fr,
    consnumber TYPE	ad_consnum,
    smtp_addr  TYPE ad_smtpadr,
  END OF ty_adr6,

  BEGIN OF ty_doc_types,
    fkart TYPE fkart,
  END OF  ty_doc_types,

  BEGIN OF ty_output,
    chkbox       TYPE checkbox,       "Chkbox
    gjahr        TYPE vbrk-gjahr,     "Year
    bukrs        TYPE vbrk-bukrs,     "Company code
    werks        TYPE vbrp-werks,     "Plant
    fkdat        TYPE vbrk-fkdat,     "Billing Date
    kunag        TYPE vbrk-kunag,     "Sold-To
    name1        TYPE kna1-name1,     "Customer Name
    shipto_name  TYPE kna1-name1,     "Ship to Name
    fkart        TYPE vbrk-fkart,     "Billing Category "Not displaying
    vtext        TYPE tvfkt-vtext,    "Billing Desc
    fktyp        TYPE vbrk-fktyp,     "Billing Type    "Not displaying
    xblnr        TYPE vbrk-xblnr,     "Customer Inv.No
    vbeln        TYPE vbrk-vbeln,     "Billing No
    netwr	       TYPE vbrk-netwr,     "Tot.Inv.Amount
    msg2         TYPE string, "tvfkt-vtext,    "IRP Status
    eway_no      TYPE string, "tvfkt-vtext,    "Eway No
    irp_date     TYPE vbrk-fkdat,     "IRP Date
    ack_no       TYPE string, "tvfkt-vtext,    "Acknowledge No
    irn_no       TYPE string, "tvfkt-vtext,    "IRN No
    filename_xml TYPE string, "tvfkt-vtext,    "XML File name "Not Displaying
    filename_pdf TYPE string, "tvfkt-vtext,    "PDF Filename
    status       TYPE string, "tvfkt-vtext,    "Staus "JOSN,PDF
    colortab     TYPE lvc_t_scol,     "Field for Coloring IRP Status Col
  END OF ty_output,

  BEGIN OF ty_irn_status,
    vbeln        TYPE vbeln_vf,
    status       TYPE tvfkt-vtext,    "Staus "JOSN,PDF
    eway_no      TYPE tvfkt-vtext,    "Eway No
    irp_date     TYPE vbrk-fkdat,     "IRP Date
    ack_no       TYPE tvfkt-vtext,    "Acknowledge No
    irn_no       TYPE tvfkt-vtext,    "IRN No
    filename_xml TYPE tvfkt-vtext,    "XML File name "Not Displaying
    filename_pdf TYPE tvfkt-vtext,    "PDF Filename
    msg2         TYPE tvfkt-vtext,    "IRP Status
  END OF ty_irn_status.

TYPES: BEGIN OF ty_hdr,
         vbeln         TYPE vbeln_vf,
         unitcode(4)   TYPE c,
         email         TYPE string,
         freight       TYPE prcd_elements-kwert, "p DECIMALS 2,
         specialcharge TYPE prcd_elements-kwert, "p DECIMALS 2,
         packingcharge TYPE prcd_elements-kwert, "p DECIMALS 2,
         refundclaim   TYPE prcd_elements-kwert, "p DECIMALS 2,
         igst          TYPE prcd_elements-kwert,  "(+) Prashanth.A.B 19.07.2022
         cgst          TYPE prcd_elements-kwert,  "(+) Prashanth.A.B 19.07.2022
         sgst          TYPE prcd_elements-kwert,  "(+) Prashanth.A.B 19.07.2022
         custinvno(16) TYPE c,
         bukrs(4)      TYPE c, "(+) Prashanth.A.B 04.06.2021
       END OF ty_hdr.

TYPES: BEGIN OF ty_transdtls,   "Transport Details for JSON Format
         vbeln          TYPE vbeln_vf,
         taxsch(3)      TYPE c, "gst - good AND service tax scheme
         suptyp(6)      TYPE c, "supplier TYPE - based ON invoice
         regrev(1)      TYPE c, "whether TEXT liability IS TO payable UNDER reverse charge
         ecmgstin(15)   TYPE c, "gstin OF e-commerce operator
         igstonintra(1) TYPE c, "igstonintra
       END OF ty_transdtls.

TYPES: BEGIN OF ty_docdtls, "Document details sections for JSON
         vbeln  TYPE vbeln_vf,
         typ(4) TYPE c,     "INV = Invoice, CRN = Credite note, DBN = Debit note
         no(10) TYPE n,     "Invoice Number - Alpha numeric
         dt(10) TYPE n,     "Invoice Dt dd/mm/yyyy
       END OF ty_docdtls.

TYPES: BEGIN OF ty_sellerdtls,  "Seller Details for JSON format
         vbeln      TYPE vbeln_vf,
         gstin(15)  TYPE c,     "GSTIN number of Seller
         lglnm(100) TYPE c,     "Legal Name
         trdnm(100) TYPE c,     "Trade Name
         addr1(100) TYPE c,     "Address line 1
         addr2(100) TYPE c,     "Address line 2
         loc(100)   TYPE c,     "Location
         pin(6)     TYPE c,     "Pin Code
         stcd(20)   TYPE c,     "State Code
         ph(10)     TYPE c,     "Phone Number
         em(100)    TYPE c,     "Email Address
         pos(2)     TYPE c,     "Pos
       END OF ty_sellerdtls.

TYPES: BEGIN OF ty_buyerdtls,   "Buyer Details for JSON format
         vbeln       TYPE vbeln_vf,
         gstin(15)   TYPE c,    "GSTIN number of Buyer
         lglnm(100)  TYPE c,    "Legal Name
         trdnm(100)  TYPE c,    "Trade Name
         addr1(100)  TYPE c,    "Address line 1
         addr2(100)  TYPE c,    "Address line 2
         loc(100)    TYPE c,    "Location
         pin(6)      TYPE c,    "Pin Code
         stcd(2)     TYPE c,    "State Code
         ph(10)      TYPE c,    "Phone Number
         em(100)     TYPE c,    "Email Address
         pos(2)      TYPE c,    "Pos
         country(20) TYPE c,    "Country
         adrnr(10)   TYPE  c,    "AddressNumber  "(+) Prashanth.A.B 04.06.2021
       END OF ty_buyerdtls.

TYPES: BEGIN OF ty_disptdtls,   "Dispatch details for JSON format
         vbeln      TYPE vbeln_vf,
         werks      TYPE werks_d,
         nm(100)    TYPE c,     "NAME
         addr1(100) TYPE c,     "address LINE 1
         addr2(100) TYPE c,     "address LINE 2
         loc(100)   TYPE c,     "location
         pin(6)     TYPE c,     "pincode
         stcd(2)    TYPE c,     "STATE CODE
       END OF ty_disptdtls.

TYPES: BEGIN OF ty_shipdtls,  "Shipping details for JSON Format
         vbeln      TYPE vbeln_vf,
         gstin(15)  TYPE  c,      "GSTIN number of seller
         lglnm(100) TYPE  c,      "Legal Name
         trdnm(100) TYPE  c,      "Trade Name
         addr1(100) TYPE  c,      "Address line 1
         addr2(100) TYPE  c,      "Address line 2
         loc(100)   TYPE  c,      "Location
         pin(6)     TYPE  c,      "Pin Code
         stcd(20)   TYPE  c,      "State Code
         country    TYPE  land1,  "Country
         adrnr(10)  TYPE  c,      "AddressNumber  "(+) Prashanth.A.B 04.06.2021
       END OF ty_shipdtls.

TYPES: BEGIN OF ty_valdtls,    "Value details for JSON format
         vbeln       TYPE  vbeln_vf,
         assval      TYPE  prcd_elements-kwert, "p DECIMALS 2,  "total assable VALUE OF ALL items
         sgstval     TYPE  prcd_elements-kwert, "p DECIMALS 2,  "total sgst VALUES OF ALL items
         cgstval     TYPE  prcd_elements-kwert, "p DECIMALS 2,  "total cgst VALUES OF ALL items
         igstval     TYPE  prcd_elements-kwert, "p DECIMALS 2,  "total igst VALUES OF ALL items
         cesval      TYPE  prcd_elements-kwert, "p DECIMALS 2,  "total cess VALUES OF ALL items
         stcesval    TYPE  prcd_elements-kwert, "p DECIMALS 2,  "total STATE cess VALUES OF ALL items
         cesnonadval TYPE  prcd_elements-kwert, "p DECIMALS 2,  "cess ON the VALUES
         rndoffamt   TYPE  prcd_elements-kwert, "p DECIMALS 2,  "ROUND OF amount
         discount    TYPE  prcd_elements-kwert, "p DECIMALS 2,  "Discount
         othchrg     TYPE  prcd_elements-kwert, "p DECIMALS 2,  "Other Charges
         totinvval   TYPE  prcd_elements-kwert, "p DECIMALS 2,  "Tot Invoice values
         totinvvalfc TYPE  prcd_elements-kwert, "p DECIMALS 2,  "Tot FINAL invoice VALUES
       END OF ty_valdtls.

TYPES: BEGIN OF ty_ewbdtls,     "E-Way Bill details for JSON format
         vbeln          TYPE vbeln_vf,
         transid(15)    TYPE c,  "Transport ID
         transname(100) TYPE c,  "Transport Name
         distance(7)    TYPE c,  "Distance
         transdocno(10) TYPE c,  "Transport Doc No
         transdocdt(10) TYPE c ,  "Transport Doc Date
         vehno(10)      TYPE c,  "Vehicale No
         vehtype(15)    TYPE c,  "Vehical Type
         transmode(5)   TYPE c,  "Transport Mode
       END OF ty_ewbdtls.

*TYPES: BEGIN OF ty_paydtls,
*         vbeln         TYPE vbeln_vf,
*         nm(100)       TYPE  c,             "Name
*         accdet(18)    TYPE  c,             "Account detail
*         mode(18)      TYPE  c,             "Mode of payment
*         fininsbr(11)  TYPE  c,             "Branch IFSC Code
*         payterm(100)  TYPE  c,             "Payement term
*         payinstr(100) TYPE  c,             "Payment instruction
*         crtrn(100)    TYPE  c,             "Credit transfer
*         dirdr(100)    TYPE  c,             "Direct Debit
*         crday(4)      TYPE  n,             "Credit days
*         paymtdue      TYPE  p DECIMALS 2,  "Payment dues
*         paidamt       TYPE  p DECIMALS 2,  "Payment amount
*       END OF ty_paydtls.

TYPES: BEGIN OF ty_itemlist,
         vbeln              TYPE vbeln_vf,
         itemno(3)          TYPE    i,                    "Item Line number
         slno(6)            TYPE    i,                    "SL Number
         prddesc(300)       TYPE    c,                    "Production Description
         isservc(1)         TYPE    c,                    "Is Service
         hsncd(8)           TYPE    c,                    "HSN code
         unitprice          TYPE    prcd_elements-kbetr,  "p DECIMALS 2,         "Unit Price
         totamt             TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Total Amount (Unit price * Qty)
         assamt             TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Assessable amount = Total Amount - discount
         gstrt              TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "GST Rate
         totitemval         TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Total Item value = Assessable +  Igst amt + cgst amt + sgst
         barcde(30)         TYPE    c,                    "Barcode
         qty                TYPE    fkimg,                "p DECIMALS 2,         "Quantity
         freeqty            TYPE    fkimg,                "p DECIMALS 2,         "Free Quantity
         unit(8)            TYPE    c,                    "Unit of Measure
         discount           TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Discount  on the item
         pretaxval          TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Pre tax value
         sgstamt            TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "SGST amount
         cgstamt            TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "CGST amount
         igstamt            TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "IGST amount
         cesrt              TYPE    prcd_elements-kbetr,  "p DECIMALS 2,         "CESS Rate
         cesamt             TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "CESS Amount
         cesnonadval        TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Cess non advol amount
         cgstrt             TYPE    prcd_elements-kbetr,  "p DECIMALS 2,         "CGST Rate
         sgstrt             TYPE    prcd_elements-kbetr,  "p DECIMALS 2,         "SGST Rate
         igstrt             TYPE    prcd_elements-kbetr,  "p DECIMALS 2,         "IGST Rate
         statecesrt         TYPE    prcd_elements-kbetr,  "p DECIMALS 2,         "State Cess Rate
         statecesamt        TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "State Cess Amount
         statecesnonadvlamt TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "State ces non advol amount
         cesnonadvlamt      TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Ces non advol amount
         othchrg            TYPE    prcd_elements-kwert,  "p DECIMALS 2,         "Other Changes
         ordlineref(50)     TYPE    c,                    "Ord line reference
         orgcntry(2)        TYPE    c,                    "Origin Country
         prdslno(20)        TYPE    c,                    "Item Serial number
         attribdtls(20)     TYPE    c,                    "Addribute details
         bchdtls(20)        TYPE    c,                    "Batch details
       END OF ty_itemlist,

       "BOC Prashanth.A.B 09.06.2021
       BEGIN OF ty_werks,
         werks TYPE werks_d,
       END OF ty_werks.
"EOC Prashanth.A.B 09.06.2021

****** File Operations *******
TYPES : BEGIN OF ty_json,
          tline TYPE string,
        END OF ty_json.
DATA: gt_json TYPE STANDARD TABLE OF ty_json,
      gs_json TYPE ty_json.

*Internal Tables JSON Formats
DATA: gt_hdr        TYPE STANDARD TABLE OF ty_hdr,
      gt_transdtls  TYPE STANDARD TABLE OF ty_transdtls,
      gt_docdtls    TYPE STANDARD TABLE OF ty_docdtls,
      gt_sellerdtls TYPE STANDARD TABLE OF ty_sellerdtls,
      gt_buyerdtls  TYPE STANDARD TABLE OF ty_buyerdtls,
      gt_disptdtls  TYPE STANDARD TABLE OF ty_disptdtls,
      gt_shipdtls   TYPE STANDARD TABLE OF ty_shipdtls,
      gt_valdtls    TYPE STANDARD TABLE OF ty_valdtls,
      gt_ewbdtls    TYPE STANDARD TABLE OF ty_ewbdtls,
*      gt_paydtls    TYPE STANDARD TABLE OF ty_paydtls,
      gt_itemlist   TYPE STANDARD TABLE OF ty_itemlist,
      gt_itemlist2  TYPE STANDARD TABLE OF ty_itemlist,
      gt_irn_status TYPE STANDARD TABLE OF ty_irn_status.

DATA: gs_hdr        TYPE ty_hdr,
      gs_transdtls  TYPE ty_transdtls,
      gs_docdtls    TYPE ty_docdtls,
      gs_sellerdtls TYPE ty_sellerdtls,
      gs_buyerdtls  TYPE ty_buyerdtls,
      gs_disptdtls  TYPE ty_disptdtls,
      gs_shipdtls   TYPE ty_shipdtls,
      gs_valdtls    TYPE ty_valdtls,
      gs_valdtls_cp TYPE ty_valdtls,
      gs_ewbdtls    TYPE ty_ewbdtls,
*      gs_paydtls    TYPE ty_paydtls,
      gs_itemlist   TYPE ty_itemlist,
      gs_t001w      TYPE t001w,
      gs_irn_status TYPE ty_irn_status.

"Variables for JSON format
DATA: gv_filename TYPE string,
      gv_line     TYPE string,
      gv_fline    TYPE string,
      gv_key      TYPE string,
      gv_value    TYPE string.

DATA: gv_dbl_quote(3)  TYPE c VALUE '"',
      gv_colon         TYPE c VALUE ':',
      gv_comma         TYPE c VALUE ',',
      gv_open_bracket  TYPE c VALUE '{',
      gv_close_bracket TYPE c VALUE '}',
      gv_rep_flag      TYPE c VALUE '0'.

DATA: gv_element       TYPE string,
      gv_element_value TYPE string,
      gv_element_type  TYPE c,
      gv_element_last  TYPE c,
      gv_lines         TYPE i.

CLASS:
  lcl_handle_events DEFINITION DEFERRED.

"Creating Objects for ALV Output
DATA:
  g_cont       TYPE REF TO cl_gui_custom_container,  "Reference to the custom container that we placed in the screen
  g_alv        TYPE REF TO cl_gui_alv_grid,  "Reference to the instance of ALV Grid
*  gt_fcat      TYPE lvc_t_fcat,  "Internal table for field catalog
  "Layout Variables

  colortab     TYPE STANDARD TABLE OF lvc_s_scol,
  gt_fcat      TYPE STANDARD TABLE OF lvc_s_fcat,
  gw_layout    TYPE lvc_s_layo,
  gt_sumryfcat TYPE lvc_t_fcat,  "Internal table for field catalog
  gs_fcat      TYPE lvc_s_fcat,  "Work area for field catalog
  gs_color     TYPE lvc_s_scol,
  g_hand       TYPE REF TO lcl_handle_events. "Reference to Tool bar buttons

"Creating output table for ALV Output
DATA:
  gt_vbrp         TYPE STANDARD TABLE OF vbrp, "ty_vbrp,
  gt_os_werks     TYPE STANDARD TABLE OF ty_werks, "(+) Prashanth.A.B 09.06.2021
  gt_adrc         TYPE STANDARD TABLE OF ty_adrc,
  gt_t005t        TYPE STANDARD TABLE OF ty_t005t,
  gt_kna1         TYPE STANDARD TABLE OF ty_kna1,
  gt_vbfa         TYPE STANDARD TABLE OF vbfa,
  gt_likp         TYPE STANDARD TABLE OF likp,
  gt_knvp         TYPE STANDARD TABLE OF ty_knvp,
  gt_konv         TYPE STANDARD TABLE OF ty_konv,
  gt_mara         TYPE STANDARD TABLE OF ty_mara,
  gt_fkart        TYPE STANDARD TABLE OF ty_doc_types,
  gt_marc         TYPE STANDARD TABLE OF marc,
  gt_makt         TYPE STANDARD TABLE OF makt,
  gt_t001         TYPE STANDARD TABLE OF t001, "Company codes
  gt_t001w        TYPE STANDARD TABLE OF t001w, "Plant codes
  gt_mbew         TYPE STANDARD TABLE OF ty_mbew,
  gt_tvfkt        TYPE STANDARD TABLE OF tvfkt,
  gt_konp         TYPE STANDARD TABLE OF konp,
  gt_j1branch     TYPE STANDARD TABLE OF j_1bbranch,
  gt_tvko         TYPE STANDARD TABLE OF ty_tvko,
  gt_adr6         TYPE STANDARD TABLE OF ty_adr6,
  gt_cdmstr       TYPE STANDARD TABLE OF zeinvoice_cm,
*  gt_prcd         TYPE STANDARD TABLE OF ty_prcd, "(-) Prashanth.A.B 29.12.2021
*  gt_prcd_cp      TYPE STANDARD TABLE OF ty_prcd, "(-) Prashanth.A.B 29.12.2021
  gt_prcd         TYPE STANDARD TABLE OF prcd_elements, "(+) Prashanth.A.B 29.12.2021
  gt_prcd_cp      TYPE STANDARD TABLE OF prcd_elements, "(+) Prashanth.A.B 29.12.2021
  gt_vbpa         TYPE STANDARD TABLE OF vbpa,
  gt_abuspartner  TYPE STANDARD TABLE OF abusinesspartner,
  gt_dfkkbptaxnum TYPE STANDARD TABLE OF dfkkbptaxnum.

DATA: gs_vbpa         TYPE vbpa,
      gs_abuspartner  TYPE abusinesspartner,
      gs_dfkkbptaxnum TYPE dfkkbptaxnum,
      gs_but020       TYPE but020, "BP: Addresses
      gs_bpadrc       TYPE adrc.

DATA: gs_konv TYPE ty_konv.

DATA: gs_vbrp   TYPE vbrp,
      gs_makt   TYPE makt,
      gs_marc   TYPE marc,
      gs_cdmstr TYPE zeinvoice_cm.
DATA:
  gt_output      TYPE STANDARD TABLE OF ty_output, "zvs_ewayform,
  gt_output2     TYPE STANDARD TABLE OF ty_output,
  gt_output_chkd TYPE STANDARD TABLE OF ty_output, "zvs_ewayform,
  gt_output3     TYPE STANDARD TABLE OF ty_output, "zvs_ewayform,
  gs_output      TYPE ty_output,

  gv_flag        TYPE boolean,
  gv_billno      TYPE string,
  gs_kna1        TYPE ty_kna1,
  gs_vbfa        TYPE vbfa,
  gs_likp        TYPE likp,
  gs_mara        TYPE ty_mara,
  gs_adrc        TYPE ty_adrc,
  gs_t001        TYPE t001,
  gs_mbew        TYPE ty_mbew,
  gs_tvfkt       TYPE tvfkt,
  gs_j1branch    TYPE j_1bbranch,
  gs_tvko        TYPE ty_tvko,
  gs_t005t       TYPE ty_t005t,
  gs_adr6        TYPE ty_adr6,
  gs_konp        TYPE konp,
*  gs_prcd        TYPE ty_prcd, "(-) Prashanth.A.B 29.12.2021
  gs_prcd        TYPE prcd_elements, "(+) Prashanth.A.B 29.12.2021
  gs_fkart       TYPE ty_doc_types,
  gs_werks       TYPE ty_werks.   "(+) Prashanth.A.B 09.06.2021

DATA: gt_vbrk TYPE STANDARD TABLE OF vbrk,
      gs_vbrk TYPE vbrk.

"Range variables
DATA : grt_fkart TYPE RANGE OF fkart,
       grs_fkart LIKE LINE OF  grt_fkart,

       grt_vkorg TYPE RANGE OF vkorg,
       grs_vkorg LIKE LINE OF  grt_vkorg,

       grt_fdate TYPE RANGE OF fdate,
       grs_fdate LIKE LINE OF grt_fdate,

       grt_bukrs TYPE RANGE OF bukrs,
       grs_bukrs LIKE LINE OF grt_bukrs.

TYPES: BEGIN OF ty_data,
         state TYPE val_text,
       END OF ty_data.

FIELD-SYMBOLS: <gfs_output> TYPE ty_output.

CONSTANTS: "Directory reading constants
  gc_asseble_tax_code        TYPE string VALUE 'ASSEBLE_TAX_CODE',
  gc_cgst_tax_code           TYPE string VALUE 'CGST_TAX_CODE',
  gc_cr_note_code            TYPE string VALUE 'CR_NOTE_CODE',
  gc_db_note_code            TYPE string VALUE 'DB_NOTE_CODE',
  gc_dir_gst_reverse_error   TYPE string VALUE 'DIR_GST_REVERSE_ERROR',
  gc_dir_gst_reverse_history TYPE string VALUE 'DIR_GST_REVERSE_HISTORY',
  gc_dir_gst_reverse_rcvd    TYPE string VALUE 'DIR_GST_REVERSE_RCVD',
  gc_dir_json_pdf            TYPE string VALUE 'DIR_JSON_PDF',
  gc_dir_out_json_pdf        TYPE string VALUE 'DIR_OUT_JSON_PDF',
  gc_dir_pdf                 TYPE string VALUE 'DIR_PDF',
  gc_igst_tax_code           TYPE string VALUE 'IGST_TAX_CODE',
  gc_igst_tax_special        TYPE string VALUE 'IGST_TAX_CODE_SPECIAL',
  gc_invoice_type_code       TYPE string VALUE 'INVOICE_TYPE_CODE',
  gc_sgst_tax_code           TYPE string VALUE 'SGST_TAX_CODE',
  gc_state_cess_tax_code     TYPE string VALUE 'STATE_CESS_TAX_CODE',
  gc_stock_transfer_code     TYPE string VALUE 'STOCK_TRANSFER_CODE',
  gc_dock_types              TYPE string VALUE 'DOC_TYPES',
  gc_gst_tax_code            TYPE string VALUE 'GST_TAX_CODES',
  gc_sales_org               TYPE string VALUE 'SALES_ORG',
  gc_inv_date_from           TYPE string VALUE 'INV_DATE_RANGE_FROM',
  gc_inv_date_to             TYPE string VALUE 'INV_DATE_RANGE_TO',
  gc_comp_code               TYPE string VALUE 'COMP_CODES',
  gc_crn_nt_doc_type         TYPE string VALUE 'CREDIT_NOTE_DOC_TYPE',
  gc_dbt_nt_doc_type         TYPE string VALUE 'DEBIT_NOTE_DOC_TYPE',
  gc_inv_doc_type            TYPE string VALUE 'INVOICE_DOC_TYPE',
  gc_stock_transfer_doc_type TYPE string VALUE 'STOCK_TRANSFER_DOC_TYPE',
  gc_overseas_export_units   TYPE string VALUE 'OVERSEAS_EXPORT_UNITS'.

CONSTANTS: "Directory reading constants
  gc_service_type TYPE mtart VALUE 'DEIN',
  gc_null(4)      TYPE c     VALUE 'Null',
  gc_number       TYPE c     VALUE 'n',
  gc_invoice_code TYPE fkart VALUE 'INV'.


DATA: gv_cgst          TYPE kschl,
      gv_sgst          TYPE kschl,
      gv_igst          TYPE kschl,
      gv_zxigst        TYPE kschl,
      gv_gst_tax_codes TYPE string,
      gv_ass           TYPE kschl,
      gv_ass1          TYPE kschl,
      gv_ass2          TYPE kschl,
      gv_ass3          TYPE kschl,
      gv_ass4          TYPE kschl,
      gv_ass5          TYPE kschl,
      gv_ass6          TYPE kschl,
      gv_ass7          TYPE kschl,
      gv_air           TYPE kschl,
      gv_sea           TYPE kschl,
      gv_rod           TYPE kschl,
      gv_cor           TYPE kschl,
      gv_pak           TYPE kschl,
      gv_pak2          TYPE kschl, "(+) Ticket 2294 Prashanth.A.B 16.08.2021
      gv_subcontract   TYPE kschl,
      gv_pf2           TYPE kschl,
      gv_dis           TYPE kschl,
      gv_cess          TYPE kschl,
      gv_inv           TYPE kschl,
      gv_dbn           TYPE kschl,
      gv_crn           TYPE kschl,
      gv_stk           TYPE kschl,
      gv_cur_val       TYPE kurrf,
      gv_comp_codes    TYPE string,
      gv_sorg          TYPE string,
      gv_inv_date      TYPE string,
      gv_doc_types     TYPE string,
      gv_bukrs         TYPE string,
      gv_outdir        TYPE string,
      gv_gst_hist      TYPE string,
      gv_gst_err       TYPE string,
      gv_gst_rcvd      TYPE string,
      gv_tcode         TYPE string,
      gv_vbeln         TYPE string,
      gv_out_json_pdf  TYPE string,
      gv_pdf_hist_dir  TYPE string,
      gv_invoice_types TYPE string,
      gv_debit_code    TYPE string VALUE 'DBN',
      gv_credit_code   TYPE string VALUE 'CRN',
      gv_os_exp_units  TYPE string,
      gv_goods_exist   TYPE string,
      gv_error(1)      TYPE c,
      gv_export_inv(5) TYPE c VALUE 'FALSE',
      gv_spl_y2fx      TYPE string.

DATA:
  gt_data     TYPE TABLE OF ty_data,
  gt_ret      TYPE TABLE OF ddshretval,
  gwa_tab     TYPE dd07v,
  gv_str      TYPE string,
  gv_eway_ret TYPE i.
DATA: g_domain TYPE dd07l-domname.

TYPES: BEGIN OF ty_tab,
         domvalue_l TYPE dd07v-domvalue_l,
         ddtext     TYPE dd07v-ddtext,
       END OF ty_tab.

DATA: gt_tab   TYPE TABLE OF dd07v,
      gw_tab   TYPE dd07v,
      gt_state TYPE TABLE OF ty_tab,
      gw_state TYPE ty_tab.

*FIELDCATLOG for Drop down table
DATA:  gt_fieldcat TYPE lvc_t_fcat.

*BDC Internal table decleration
DATA: gt_bdcdata TYPE TABLE OF bdcdata . "BDCDATA
DATA: gs_bdcdata TYPE bdcdata .         "Work area BDCDATA
DATA: gt_bdcmsg TYPE TABLE OF bdcmsgcoll,
      gs_bdcmsg TYPE bdcmsgcoll. "BDC message table

DATA:
  w_str      TYPE string.

CONSTANTS: gc_x          VALUE 'X'.

*Variables and tables for drop down fields
DATA: it_val TYPE vrm_values,
      w_line LIKE LINE OF it_val.

DATA: gt_list     TYPE vrm_values.
DATA: gwa_list    TYPE vrm_value.
DATA: gt_values  TYPE TABLE OF dynpread,
      gwa_values TYPE dynpread.

*SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
*SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-002.
*SELECT-OPTIONS:
*             so_comp  FOR vbrk-bukrs NO INTERVALS NO-EXTENSION,
*             so_vkorg FOR vbrk-vkorg,
*             so_vbeln FOR vbrk-vbeln,
*             so_fkart FOR vbrk-fkart,
*             so_fdate FOR vbrk-fkdat.
*SELECTION-SCREEN END OF BLOCK b2.
*
*SELECTION-SCREEN BEGIN OF BLOCK b3 WITH FRAME TITLE text-003.
*PARAMETERS: p_dir  TYPE rlgrap-filename,  "string,
*            p_json TYPE rlgrap-filename,  "string,
*            p_pdf  TYPE rlgrap-filename,  "string.
*            p_xml  TYPE rlgrap-filename.
*SELECTION-SCREEN END OF BLOCK b3.
*
*SELECTION-SCREEN BEGIN OF BLOCK b4 WITH FRAME TITLE text-004.
*PARAMETERS: p_assval TYPE konv-kschl,  "Ass Val
*            p_cgst   TYPE konv-kschl,  "cgst Code
*            p_sgst   TYPE konv-kschl,  "sgst Code
*            p_igst   TYPE konv-kschl,  "igst Code
*            p_cesval TYPE konv-kschl,  "cess val
*            p_sesval TYPE konv-kschl.  "sess val
*SELECTION-SCREEN END OF BLOCK b4.
*
*SELECTION-SCREEN BEGIN OF BLOCK b5 WITH FRAME TITLE text-005.
*PARAMETERS: p_inv    TYPE konv-kschl,  "Invoice type code
*            p_dbnote TYPE konv-kschl,  "DB note billing type code
*            p_crnote TYPE konv-kschl,  "CR not billing type
*            p_sttrns TYPE konv-kschl.  "Stock Trnasfer billing type
*SELECTION-SCREEN END OF BLOCK b5.
*SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF SCREEN 0101 AS WINDOW TITLE TEXT-006.
PARAMETERS:
  p_trcd      TYPE char20   OBLIGATORY,         "Transport Code
  p_trid      TYPE char15   OBLIGATORY,         "Transport ID GSTINo
  p_vehno     TYPE char10   OBLIGATORY,         "Vehical no
  p_vehtyp    TYPE char1    OBLIGATORY,         "Vehical type
  p_docid     TYPE char20   OBLIGATORY,         "Document ID
  p_docdt     TYPE sy-datum OBLIGATORY,         "Document Date
  p_dist(5)   TYPE i,                           "Distance
  p_trmod     TYPE c        OBLIGATORY,         "Trasnsport mode
  p_port      TYPE char20   MODIF ID exp,       "Port Name
  p_pstate(2) TYPE c        MODIF ID exp,       "Port State
  p_pin(6)    TYPE c        MODIF ID exp.       "Port pincode
SELECTION-SCREEN END OF SCREEN 0101.

INITIALIZATION.
*  "Road-1, Rail-2, Air-3, Ship-4

AT SELECTION-SCREEN OUTPUT.
  IF gv_export_inv NE 'TRUE'.
    LOOP AT SCREEN.
      IF screen-group1 = 'EXP'.
        screen-input  = 0.
        screen-invisible = 1.
        MODIFY SCREEN.
      ENDIF.
      IF screen-group2 = 'DSP'.
        screen-input  = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.
