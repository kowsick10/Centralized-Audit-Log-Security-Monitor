CLASS lhc_SecurityLog DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR SecurityLog RESULT result.

    METHODS setInitialValues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR SecurityLog~setInitialValues.

    METHODS validateSeverity FOR VALIDATE ON SAVE
      IMPORTING keys FOR SecurityLog~validateSeverity.

ENDCLASS.

CLASS lhc_SecurityLog IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD setInitialValues.
    " 1. Read the record keys
    READ ENTITIES OF ZR_SEC_LOG_083 IN LOCAL MODE
      ENTITY SecurityLog
        FIELDS ( UserId EventTimestamp )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_logs).

    " 2. Calculate Timestamp and User
    " GET TIME STAMP FIELD is the most robust way for tzntstmpl in many environments
    DATA: lv_ts TYPE tzntstmpl.
    GET TIME STAMP FIELD lv_ts.

    " 3. Update the entities
    MODIFY ENTITIES OF ZR_SEC_LOG_083 IN LOCAL MODE
      ENTITY SecurityLog
        UPDATE FIELDS ( UserId EventTimestamp )
        WITH VALUE #( FOR log IN lt_logs (
          %tky           = log-%tky
          UserId         = sy-uname
          EventTimestamp = lv_ts
        ) )
      REPORTED DATA(lt_reported).
  ENDMETHOD.

  METHOD validateSeverity.
    READ ENTITIES OF ZR_SEC_LOG_083 IN LOCAL MODE
      ENTITY SecurityLog
        FIELDS ( Severity )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_logs).

    LOOP AT lt_logs INTO DATA(ls_log).
      DATA(lv_severity) = TO_UPPER( ls_log-Severity ).

      IF lv_severity <> 'INFO' AND
         lv_severity <> 'WARNING' AND
         lv_severity <> 'CRITICAL'.

        APPEND VALUE #( %tky = ls_log-%tky ) TO failed-securitylog.

        APPEND VALUE #( %tky = ls_log-%tky
                        %element-severity = if_abap_behv=>mk-on
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Invalid Severity: Use INFO, WARNING, or CRITICAL' )
                      ) TO reported-securitylog.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
