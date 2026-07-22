//@EndUserText.label: 'MFXN dettaglio recuperabili per classe'
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.allowExtensions: true
//@Search.searchable: true
//define root view entity /EACM/C_MFXN_DLINE
//  provider contract transactional_query
//  as projection on /EACM/I_MFXN_ZPRDP
//{
//  key Bukrs,
//  key Zcdaz,
//  key RecoveryPeriod,
//  key Waerk,
//  key Vkorg,
//  key Vtweg,
//  key Zclpr,
//  key Vbeln,
//  key Posnr,
//  key Zidag,
//  key Zidrg,
//
//      Gjahr,
//      Belnr,
//      Kunrg,
//      Fkdat,
//      Zamco,
//      Ztpcd,
//      Zstre,
//      Zdtsf,
//      Ziprv,
//      Zirec,
//      HasOpenAmount
//}
//where Zclpr <> 'ANTICIPI'

@EndUserText.label: 'MFXN dettaglio recuperabili per classe'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity /EACM/C_MFXN_DLINE
  provider contract transactional_query
  as projection on /EACM/I_MFXN_ZPRDP
{
  key Bukrs,
  key Zcdaz,
  key RecoveryPeriod,
  key Waerk,
  key Vkorg,
  key Vtweg,
  key Zclpr,
  key Vbeln,
  key Posnr,
  key Zidag,
  key Zidrg,

      Gjahr,
      Belnr,
      Kunrg,
      Fkdat,
      Zamco,
      Ztpcd,
      Zstre,
      Zdtsf,
      Zcaan,
      Ziprv,
      Zirec,
      HasOpenAmount
}
where Zcaan = ' '
