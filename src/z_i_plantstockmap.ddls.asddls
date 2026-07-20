@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Plant'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_PlantStockMap
  as select from zplant_stock as Stock
  association [1..1] to zplant_adrc as _Addr on $projection.Plant = _Addr.werks
{
    key matnr as Material,
    key werks as Plant,
    key lgort as StorageLocation,
    _Addr.land1 as Country,
    _Addr.latitude as Latitude,
    _Addr.longitude as Longitude,
    _Addr.city as City,
    /*labst as AvailableStock,*/
    @DefaultAggregation: #SUM
    cast( labst as abap.dec( 13, 3 ) ) as AvailableStock,
    
    /* Admin Fields for UI */
    @Semantics.user.createdBy: true
    Stock.created_by as CreatedBy,
    @Semantics.systemDateTime.createdAt: true
    Stock.created_at as CreatedAt,
    @Semantics.user.lastChangedBy: true
    Stock.changed_by as LastChangedBy,
    @Semantics.systemDateTime.lastChangedAt: true
    Stock.changed_on as LastChangedAt
}
