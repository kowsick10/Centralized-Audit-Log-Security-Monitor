@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root Data Model for Security Log'
define root view entity ZR_SEC_LOG_083
  as select from zsec_log_083
{
  key log_uuid              as LogUuid,
  object_name               as ObjectName,
  event_type                as EventType,
  severity                  as Severity,
  user_id                   as UserId,
  event_timestamp           as EventTimestamp,
  description               as Description,
  
  /* CRITICALITY LOGIC FOR COLORS */
  case severity
      when 'LOW'      then 3  -- Green
      when 'MEDIUM'   then 2  -- Yellow
      when 'HIGH'     then 1  -- Red
      when 'CRITICAL' then 1  -- Red
      else 0                  -- Neutral
  end                       as SeverityCriticality,

  @Semantics.user.createdBy: true
  created_by                as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at                as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by           as LastChangedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at           as LastChangedAt,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at     as LocalLastChangedAt
}
