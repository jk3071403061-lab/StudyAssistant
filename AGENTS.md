# StudyAssistant Agent Notes

## Project Shape

- `Application/` is the HarmonyOS atomic service client.
- `CloudProgram/` contains AGC cloud assets, including Cloud DB schema and seed data.
- Main ArkTS code lives in `Application/entry/src/main/ets`.
- Cloud initialization is in `viewmodels/CloudServiceVM.ets`.
- The active card data path is `data/CardRepositoryNew.ets`; the older `data/CardRepository.ets` is an in-memory legacy repository and should not be used by user-facing cloud flows.

## Build Commands

Run from `Application/`.

```powershell
$env:DEVECO_SDK_HOME = 'D:\Huawei\DevEco Studio\sdk'
$env:JAVA_HOME = 'D:\Huawei\DevEco Studio\jbr'
$env:PATH = 'D:\Huawei\DevEco Studio\jbr\bin;D:\Huawei\DevEco Studio\tools\ohpm\bin;' + $env:PATH
& 'D:\Huawei\DevEco Studio\tools\ohpm\bin\ohpm.bat' install --all
& 'D:\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat' assembleApp --no-daemon --stacktrace
```

Signed outputs are generated under:

- `Application/build/outputs/default/Application-default-signed.app`
- `Application/entry/build/default/outputs/default/entry-default-signed.hap`

## Runtime Flow

- `EntryAbility.ets` must load `pages/Index`, not `pages/HomePage`, so `NavigationManager.initialize()` runs.
- `Index.ets` owns the `NavPathStack` and registers Home, detail, create, edit, and quick review destinations.
- Home card list, detail, create/edit, quick review, and profile stats should use `cardRepositoryNew`.
- `MemoryCardCloud.ets` must expose `naturalbase_ClassName()` returning `MemoryCard` for Cloud DB object mapping.

## Cloud Notes

- AGC config files are in `Application/AppScope/resources/rawfile/`.
- Cloud DB zone name is `default`.
- Cloud object type is `MemoryCard`.
- If AGC auth fails on device, check DevEco logs for `CloudServiceVM`.
- Local signing certificate SHA-256 observed during this session:
  `99:5E:7A:6D:D0:42:6A:70:DA:DC:91:B7:72:23:C9:F7:A9:84:24:A0:0E:1C:A5:0B:B7:6C:BD:EA:8B:C7:8F:30`

## Known Warnings

- `@hw-agconnect/auth@1.0.5` emits ArkTS strict typing warnings from dependency files.
- `page_show` resource name conflicts appear between the auth dependency and app resources.
- Some app APIs are deprecated (`showToast`, `animateTo`, photo picker APIs), but they do not block the current build.

## Verification Checklist

- Build succeeds with `assembleApp`.
- Home list loads cloud cards.
- Tapping a card opens detail through Navigation.
- Tapping the detail card flips between question and answer.
- Creating a card calls `cardRepositoryNew.addCard()` and uploads through Cloud DB.
- Marking review status calls `cardRepositoryNew.updateCard()`.
- Profile stats load from cloud cards and count `MASTERED` versus `NEEDS_REVIEW`.
