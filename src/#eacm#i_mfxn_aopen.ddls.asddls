@EndUserText.label: 'MFXN anticipi aperti diretti ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_MFXN_AOPEN
  as select from /EACM/I_MFXN_ZPRDP as z
{
  key z.Bukrs as Bukrs,
  key z.Zcdaz as Zcdaz,
  key z.RecoveryPeriod as RecoveryPeriod,
  key z.Waerk as Waerk,
  key z.Vkorg as Vkorg,
  key z.Vtweg as Vtweg,
  key z.Zclpr as Zclpr,
  key z.Vbeln as Vbeln,
  key z.Posnr as Posnr,
  key z.Zidag as Zidag,
  key z.Zidrg as Zidrg,

      z.Gjahr as Gjahr,
      z.Belnr as Belnr,
      z.Kunrg as Kunrg,
      z.Fkdat as Fkdat,
      z.Zamco as Zamco,

      @Semantics.amount.currencyCode: 'Waerk'
      z.Ziman as Ziman,

      @Semantics.amount.currencyCode: 'Waerk'
      z.Zirec as Zirec
}
where z.Zcaan = 'X'
