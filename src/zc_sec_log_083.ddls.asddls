@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for Security Log'
@Metadata.allowExtensions: true
define root view entity ZC_SEC_LOG_083
  provider contract transactional_query
  as projection on ZR_SEC_LOG_083
{
    key LogUuid,
    ObjectName,
    EventType,
    Severity,
    UserId,
    EventTimestamp,
    Description,
    
    /* This field MUST be here for the MDE to use it for color */
    SeverityCriticality, 
    
    CreatedAt,
    LastChangedAt
}
