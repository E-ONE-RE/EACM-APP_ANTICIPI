@EndUserText.label: 'MFXN anticipi'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/C_MFXN_AOPEN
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
      Ziman,
      Zirec
}
where Zcaan = 'X'
