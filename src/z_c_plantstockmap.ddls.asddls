@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Z_C_PlantStockMap'
@Metadata.ignorePropagatedAnnotations: true
@Analytics.dataCategory:  #CUBE
@Metadata.allowExtensions: true
define root view entity Z_C_PlantStockMap
  provider contract transactional_query
  as projection on Z_I_PlantStockMap
{
    key Material,
    key Plant,
    key StorageLocation,
    Country,
    City,
    Latitude,
    Longitude,
    @Aggregation.default:  #SUM
    AvailableStock

}
