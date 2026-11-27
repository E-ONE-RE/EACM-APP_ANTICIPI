@EndUserText.label: 'MFXN recuperi diretti ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/I_MFXN_RECOVERY
  as select from /EACM/I_MFXN_RHDR as h
    left outer join /EACM/I_MFXN_ASUM as a
      on  a.Bukrs = h.Bukrs
      and a.Zcdaz = h.Zcdaz
      and a.Zamco = h.Zamco
      and a.Waerk = h.Waerk
  association [0..*] to /EACM/I_MFXN_DSUM as _Summaries
    on  _Summaries.Bukrs = $projection.Bukrs
    and _Summaries.Zcdaz = $projection.Zcdaz
    and _Summaries.Zamco = $projection.Zamco
    and _Summaries.Waerk = $projection.Waerk
  association [0..*] to /EACM/I_MFXN_AOPEN as _Advances
    on  _Advances.Bukrs = $projection.Bukrs
    and _Advances.Zcdaz = $projection.Zcdaz
    and _Advances.RecoveryPeriod = $projection.Zamco
    and _Advances.Waerk = $projection.Waerk
{
  key h.Bukrs as Bukrs,
  key h.Zcdaz as Zcdaz,
  key h.Zamco as Zamco,
  key h.Waerk as Waerk,

      h.AdvanceCount as AdvanceCount,
      h.FirstBillingDate as FirstBillingDate,
      h.LastBillingDate as LastBillingDate,

      @Semantics.amount.currencyCode: 'Waerk'
      a.TotalAdvance as TotalAdvance,

      @Semantics.amount.currencyCode: 'Waerk'
      h.TotalRecovered as TotalRecovered,

      @Semantics.amount.currencyCode: 'Waerk'
      h.TotalCommission as TotalCommission,

      _Summaries,
      _Advances
}
