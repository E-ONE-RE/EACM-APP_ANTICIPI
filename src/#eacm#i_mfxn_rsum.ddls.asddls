@EndUserText.label: 'MFXN recuperato diretto ZPRAR'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_MFXN_RSUM
  as select from /EACM/I_MFXN_CUTOFF as c
    inner join /eacm/zprar as r
      on  r.bukrs = c.Bukrs
      and r.zcdaz = c.Zcdaz
      and r.zwaer = c.Waerk
      and r.zamco <= c.RecoveryPeriod
{
  key c.Bukrs as Bukrs,
  key c.Zcdaz as Zcdaz,
  key c.RecoveryPeriod as Zamco,
  key c.Waerk as Waerk,
  key r.vkorg as Vkorg,
  key r.vtweg as Vtweg,
  key r.zclpr as Zclpr,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( r.zirec ) as TotalRecovered
}
where r.ztpan = ''
group by
  c.Bukrs,
  c.Zcdaz,
  c.RecoveryPeriod,
  c.Waerk,
  r.vkorg,
  r.vtweg,
  r.zclpr
