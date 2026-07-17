/// The current content language, kept in sync with the app locale by
/// [LocaleController]. Read by [ApiClient] (sent as `?lang=` so the backend
/// returns localized shop/service/barber names) and by price formatting
/// (Arabic-Indic numerals for ar/ckb). One of: 'en' | 'ar' | 'ckb'.
String appLang = 'en';

void setAppLang(String? code) {
  appLang = (code == 'ar' || code == 'ckb') ? code! : 'en';
}
