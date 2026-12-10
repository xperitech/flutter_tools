/// The text of one language. Messages contain the placeholders
/// `{currentVersion}` and `{newVersion}`.
typedef PromptTranslation = ({
  String requiredTitle,
  String requiredMessage,
  String optionalTitle,
  String optionalMessage,
  String updateButton,
  String laterButton,
});

/// Prompt text by language tag (`Locale.toLanguageTag()`).
///
/// Messages avoid formal/informal address where a language distinguishes
/// them (e.g. German "Installierte Version: …" rather than du/Sie).
const Map<String, PromptTranslation> promptTranslations = {
  'en': (
    requiredTitle: 'Update required',
    requiredMessage:
        'Version {newVersion} is required to keep using the app. '
        'You have {currentVersion}.',
    optionalTitle: 'Update available',
    optionalMessage:
        'Version {newVersion} is available. You have {currentVersion}.',
    updateButton: 'Update',
    laterButton: 'Later',
  ),
  'nb': (
    requiredTitle: 'Oppdatering kreves',
    requiredMessage:
        'Versjon {newVersion} kreves for å fortsette å bruke appen. '
        'Du har {currentVersion}.',
    optionalTitle: 'Oppdatering tilgjengelig',
    optionalMessage:
        'Versjon {newVersion} er tilgjengelig. Du har {currentVersion}.',
    updateButton: 'Oppdater',
    laterButton: 'Senere',
  ),
  'nn': (
    requiredTitle: 'Oppdatering krevst',
    requiredMessage:
        'Versjon {newVersion} krevst for å halde fram med å bruke appen. '
        'Du har {currentVersion}.',
    optionalTitle: 'Oppdatering tilgjengeleg',
    optionalMessage:
        'Versjon {newVersion} er tilgjengeleg. Du har {currentVersion}.',
    updateButton: 'Oppdater',
    laterButton: 'Seinare',
  ),
  'da': (
    requiredTitle: 'Opdatering påkrævet',
    requiredMessage:
        'Version {newVersion} er påkrævet for at fortsætte med at bruge '
        'appen. Du har {currentVersion}.',
    optionalTitle: 'Opdatering tilgængelig',
    optionalMessage:
        'Version {newVersion} er tilgængelig. Du har {currentVersion}.',
    updateButton: 'Opdater',
    laterButton: 'Senere',
  ),
  'sv': (
    requiredTitle: 'Uppdatering krävs',
    requiredMessage:
        'Version {newVersion} krävs för att fortsätta använda appen. '
        'Du har {currentVersion}.',
    optionalTitle: 'Uppdatering tillgänglig',
    optionalMessage:
        'Version {newVersion} finns tillgänglig. Du har {currentVersion}.',
    updateButton: 'Uppdatera',
    laterButton: 'Senare',
  ),
  'fi': (
    requiredTitle: 'Päivitys vaaditaan',
    requiredMessage:
        'Sovelluksen käytön jatkaminen edellyttää versiota {newVersion}. '
        'Sinulla on versio {currentVersion}.',
    optionalTitle: 'Päivitys saatavilla',
    optionalMessage:
        'Versio {newVersion} on saatavilla. '
        'Sinulla on versio {currentVersion}.',
    updateButton: 'Päivitä',
    laterButton: 'Myöhemmin',
  ),
  'de': (
    requiredTitle: 'Update erforderlich',
    requiredMessage:
        'Version {newVersion} ist erforderlich, um die App weiter zu nutzen. '
        'Installierte Version: {currentVersion}.',
    optionalTitle: 'Update verfügbar',
    optionalMessage:
        'Version {newVersion} ist verfügbar. '
        'Installierte Version: {currentVersion}.',
    updateButton: 'Aktualisieren',
    laterButton: 'Später',
  ),
  'fr': (
    requiredTitle: 'Mise à jour requise',
    requiredMessage:
        'La version {newVersion} est requise pour continuer à utiliser '
        'l’application. Version installée\u00A0: {currentVersion}.',
    optionalTitle: 'Mise à jour disponible',
    optionalMessage:
        'La version {newVersion} est disponible. '
        'Version installée\u00A0: {currentVersion}.',
    updateButton: 'Mettre à jour',
    laterButton: 'Plus tard',
  ),
  'es': (
    requiredTitle: 'Actualización obligatoria',
    requiredMessage:
        'Se necesita la versión {newVersion} para seguir usando la app. '
        'Versión instalada: {currentVersion}.',
    optionalTitle: 'Actualización disponible',
    optionalMessage:
        'La versión {newVersion} está disponible. '
        'Versión instalada: {currentVersion}.',
    updateButton: 'Actualizar',
    laterButton: 'Más tarde',
  ),
  'it': (
    requiredTitle: 'Aggiornamento obbligatorio',
    requiredMessage:
        'La versione {newVersion} è necessaria per continuare a usare '
        'l’app. Versione installata: {currentVersion}.',
    optionalTitle: 'Aggiornamento disponibile',
    optionalMessage:
        'La versione {newVersion} è disponibile. '
        'Versione installata: {currentVersion}.',
    updateButton: 'Aggiorna',
    laterButton: 'Più tardi',
  ),
  'pt-BR': (
    requiredTitle: 'Atualização obrigatória',
    requiredMessage:
        'A versão {newVersion} é necessária para continuar usando o app. '
        'Versão instalada: {currentVersion}.',
    optionalTitle: 'Atualização disponível',
    optionalMessage:
        'A versão {newVersion} está disponível. '
        'Versão instalada: {currentVersion}.',
    updateButton: 'Atualizar',
    laterButton: 'Mais tarde',
  ),
  'pt-PT': (
    requiredTitle: 'Atualização obrigatória',
    requiredMessage:
        'A versão {newVersion} é necessária para continuar a utilizar a '
        'aplicação. Versão instalada: {currentVersion}.',
    optionalTitle: 'Atualização disponível',
    optionalMessage:
        'A versão {newVersion} está disponível. '
        'Versão instalada: {currentVersion}.',
    updateButton: 'Atualizar',
    laterButton: 'Mais tarde',
  ),
  'nl': (
    requiredTitle: 'Update vereist',
    requiredMessage:
        'Versie {newVersion} is vereist om de app te blijven gebruiken. '
        'Geïnstalleerde versie: {currentVersion}.',
    optionalTitle: 'Update beschikbaar',
    optionalMessage:
        'Versie {newVersion} is beschikbaar. '
        'Geïnstalleerde versie: {currentVersion}.',
    updateButton: 'Bijwerken',
    laterButton: 'Later',
  ),
  'pl': (
    requiredTitle: 'Wymagana aktualizacja',
    requiredMessage:
        'Do dalszego korzystania z aplikacji wymagana jest wersja '
        '{newVersion}. Zainstalowana wersja: {currentVersion}.',
    optionalTitle: 'Dostępna aktualizacja',
    optionalMessage:
        'Dostępna jest wersja {newVersion}. '
        'Zainstalowana wersja: {currentVersion}.',
    updateButton: 'Aktualizuj',
    laterButton: 'Później',
  ),
  'cs': (
    requiredTitle: 'Je nutná aktualizace',
    requiredMessage:
        'Pro další používání aplikace je nutná verze {newVersion}. '
        'Nainstalovaná verze: {currentVersion}.',
    optionalTitle: 'Je k dispozici aktualizace',
    optionalMessage:
        'Je k dispozici verze {newVersion}. '
        'Nainstalovaná verze: {currentVersion}.',
    updateButton: 'Aktualizovat',
    laterButton: 'Později',
  ),
  'uk': (
    requiredTitle: 'Потрібне оновлення',
    requiredMessage:
        'Щоб і надалі користуватися застосунком, потрібна версія '
        '{newVersion}. Встановлена версія: {currentVersion}.',
    optionalTitle: 'Доступне оновлення',
    optionalMessage:
        'Доступна версія {newVersion}. '
        'Встановлена версія: {currentVersion}.',
    updateButton: 'Оновити',
    laterButton: 'Пізніше',
  ),
  'ru': (
    requiredTitle: 'Требуется обновление',
    requiredMessage:
        'Чтобы продолжить пользоваться приложением, нужна версия '
        '{newVersion}. Установленная версия: {currentVersion}.',
    optionalTitle: 'Доступно обновление',
    optionalMessage:
        'Доступна версия {newVersion}. '
        'Установленная версия: {currentVersion}.',
    updateButton: 'Обновить',
    laterButton: 'Позже',
  ),
  'tr': (
    requiredTitle: 'Güncelleme gerekli',
    requiredMessage:
        'Uygulamayı kullanmaya devam etmek için {newVersion} sürümü '
        'gerekli. Yüklü sürüm: {currentVersion}.',
    optionalTitle: 'Güncelleme mevcut',
    optionalMessage:
        '{newVersion} sürümü mevcut. Yüklü sürüm: {currentVersion}.',
    updateButton: 'Güncelle',
    laterButton: 'Daha sonra',
  ),
  'ar': (
    requiredTitle: 'تحديث مطلوب',
    requiredMessage:
        'يلزم الإصدار {newVersion} لمواصلة استخدام التطبيق. '
        'الإصدار المثبّت: {currentVersion}.',
    optionalTitle: 'يتوفر تحديث',
    optionalMessage:
        'الإصدار {newVersion} متاح. الإصدار المثبّت: {currentVersion}.',
    updateButton: 'تحديث',
    laterButton: 'لاحقًا',
  ),
  'hi': (
    requiredTitle: 'अपडेट ज़रूरी है',
    requiredMessage:
        'ऐप का इस्तेमाल जारी रखने के लिए वर्शन {newVersion} ज़रूरी है। '
        'इंस्टॉल किया गया वर्शन: {currentVersion}',
    optionalTitle: 'अपडेट उपलब्ध है',
    optionalMessage:
        'वर्शन {newVersion} उपलब्ध है। '
        'इंस्टॉल किया गया वर्शन: {currentVersion}',
    updateButton: 'अपडेट करें',
    laterButton: 'बाद में',
  ),
  'id': (
    requiredTitle: 'Pembaruan diperlukan',
    requiredMessage:
        'Versi {newVersion} diperlukan untuk terus menggunakan aplikasi. '
        'Versi terpasang: {currentVersion}.',
    optionalTitle: 'Pembaruan tersedia',
    optionalMessage:
        'Versi {newVersion} tersedia. Versi terpasang: {currentVersion}.',
    updateButton: 'Perbarui',
    laterButton: 'Nanti',
  ),
  'vi': (
    requiredTitle: 'Cần cập nhật',
    requiredMessage:
        'Cần phiên bản {newVersion} để tiếp tục sử dụng ứng dụng. '
        'Phiên bản hiện tại: {currentVersion}.',
    optionalTitle: 'Đã có bản cập nhật',
    optionalMessage:
        'Đã có phiên bản {newVersion}. '
        'Phiên bản hiện tại: {currentVersion}.',
    updateButton: 'Cập nhật',
    laterButton: 'Để sau',
  ),
  'ja': (
    requiredTitle: 'アップデートが必要です',
    requiredMessage:
        'アプリを引き続き使用するには、バージョン{newVersion}が必要です。'
        '現在のバージョン：{currentVersion}',
    optionalTitle: 'アップデートがあります',
    optionalMessage: 'バージョン{newVersion}を利用できます。現在のバージョン：{currentVersion}',
    updateButton: 'アップデート',
    laterButton: '後で',
  ),
  'ko': (
    requiredTitle: '업데이트 필요',
    requiredMessage:
        '앱을 계속 사용하려면 {newVersion} 버전으로 업데이트해야 합니다. '
        '현재 버전: {currentVersion}',
    optionalTitle: '업데이트 가능',
    optionalMessage: '{newVersion} 버전을 사용할 수 있습니다. 현재 버전: {currentVersion}',
    updateButton: '업데이트',
    laterButton: '나중에',
  ),
  'zh-Hans': (
    requiredTitle: '需要更新',
    requiredMessage: '需要版本 {newVersion} 才能继续使用此应用。当前版本：{currentVersion}',
    optionalTitle: '有可用更新',
    optionalMessage: '版本 {newVersion} 现已推出。当前版本：{currentVersion}',
    updateButton: '更新',
    laterButton: '稍后',
  ),
  'zh-Hant': (
    requiredTitle: '需要更新',
    requiredMessage: '需要版本 {newVersion} 才能繼續使用此 App。目前版本：{currentVersion}',
    optionalTitle: '有可用的更新',
    optionalMessage: '版本 {newVersion} 現已推出。目前版本：{currentVersion}',
    updateButton: '更新',
    laterButton: '稍後',
  ),
};
