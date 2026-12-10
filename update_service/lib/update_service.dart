/// Checks the App Store and Google Play for a newer version of your app.
///
/// Create an [UpdateService] with [UpdateService.createDefault], call
/// [UpdateService.checkStatus] and react to the returned [UpdateStatus]:
///
/// * [UpdateRequired] – block the app and ask the user to update
///   (only when you pass a `forceUpdateVersion`),
/// * [UpdateOptional] – suggest the update,
/// * [UpdateUpToDate] – nothing to do,
/// * [UpdateUnknown] – the status couldn't be determined; carry on.
///
/// [UpdateService.openStore] opens the app's store page.
///
/// [UpdatePromptStrings] has ready-made, translated text for your prompts.
library;

export 'package:update_service/src/update_prompt_strings.dart'
    show UpdatePromptStrings;
export 'package:update_service/src/update_service.dart' show UpdateService;
export 'package:update_service/src/update_status.dart'
    show
        UpdateStatus,
        UpdateRequired,
        UpdateOptional,
        UpdateUpToDate,
        UpdateUnknown;
