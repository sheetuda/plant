CLASS zcl_dr_plant_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DR_PLANT_DATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    GET TIME STAMP FIELD DATA(lv_ts).
    DATA(lv_user) = sy-uname.

    " 1. Prepare Address Data
    DATA lt_adrc TYPE TABLE OF zplant_adrc.

    lt_adrc = VALUE #(
      " Original Data
      ( werks = '1000' land1 = 'DE' city = 'Berlin'        latitude = '52.52' longitude = '13.40' )
      ( werks = '2000' land1 = 'US' city = 'New York'      latitude = '40.71' longitude = '-74.00' )
      ( werks = '3000' land1 = 'IN' city = 'Mumbai'        latitude = '19.07' longitude = '72.87' )

      " Middle East & Asia
      ( werks = '4000' land1 = 'AE' city = 'Dubai'         latitude = '25.20' longitude = '55.27' )
      ( werks = '4100' land1 = 'CN' city = 'Shanghai'      latitude = '31.23' longitude = '121.47' )

      " Africa
      ( werks = '5000' land1 = 'ZA' city = 'Cape Town'     latitude = '-33.92' longitude = '18.42' )
      ( werks = '5100' land1 = 'NG' city = 'Lagos'         latitude = '6.52'  longitude = '3.37' )

      " Europe
      ( werks = '6000' land1 = 'GB' city = 'London'        latitude = '51.50' longitude = '-0.12' )
      ( werks = '6100' land1 = 'FR' city = 'Paris'         latitude = '48.85' longitude = '2.35' )
      ( werks = '6200' land1 = 'IT' city = 'Rome'          latitude = '41.90' longitude = '12.49' )

      " Additional Data
      ( werks = '7000' land1 = 'US' city = 'San Jose'      latitude = '37.33' longitude = '-121.88' )
      ( werks = '7100' land1 = 'IN' city = 'Bangalore'     latitude = '12.97' longitude = '77.59' )
    ).

    " Fill Admin Fields
    LOOP AT lt_adrc ASSIGNING FIELD-SYMBOL(<fs_adrc>).
      <fs_adrc>-created_by = lv_user.
      <fs_adrc>-created_at = lv_ts.
      <fs_adrc>-local_last_changed = lv_ts.
    ENDLOOP.

    " 2. UPSERT Address Data (Update if exists, Insert if not)
    MODIFY zplant_adrc FROM TABLE @lt_adrc.

    " 3. Generate Stock Records
    DATA lt_stock TYPE TABLE OF zplant_stock.
    DATA(lv_plant_count) = lines( lt_adrc ).

    " Create Random Generators for stock quantities and distribution logic
    DATA(lo_prng_stock) = cl_abap_random_int=>create( seed = cl_abap_random=>seed( ) min = 5 max = 850 ).
    DATA(lo_prng_chance) = cl_abap_random_int=>create( seed = cl_abap_random=>seed( ) min = 1 max = 100 ).

    " Generate 30 Distinct Materials
    DO 30 TIMES.
      DATA(lv_matnr) = |MAT-{ sy-index WIDTH = 3 ALIGN = RIGHT PAD = '0' }|.

      " For each material, loop through all plants
      LOOP AT lt_adrc INTO DATA(ls_plant).

        " Give each material a 60% chance to exist in this specific plant
        IF lo_prng_chance->get_next( ) <= 60.
          APPEND VALUE #(
            matnr              = lv_matnr
            werks              = ls_plant-werks
            lgort              = 'L001'
            labst              = lo_prng_stock->get_next( ) " Randomize stock amount
            meins              = 'EA'
            created_by         = lv_user
            created_at         = lv_ts
            local_last_changed = lv_ts
          ) TO lt_stock.
        ENDIF.

      ENDLOOP.
    ENDDO.

    " 4. UPSERT Stock Data (Update if exists, Insert if not)
    MODIFY zplant_stock FROM TABLE @lt_stock.

    out->write( |Database UPSERT complete. Added/Updated { lv_plant_count } Plants and { lines( lt_stock ) } Stock records.| ).

  ENDMETHOD.
ENDCLASS.
