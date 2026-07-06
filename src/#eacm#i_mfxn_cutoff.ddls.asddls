@EndUserText.label: 'MFXN competenze recupero fino a'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_MFXN_CUTOFF
  as select from /eacm/zprdp as z
{
  key z.bukrs as Bukrs,
  key z.zcdaz as Zcdaz,
  key z.zamco as RecoveryPeriod,
  key z.waerk as Waerk
}
group by
  z.bukrs,
  z.zcdaz,
  z.zamco,
  z.waerk
