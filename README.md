# StudyAssistant

StudyAssistant is a HarmonyOS NEXT atomic-service project for memory-card learning, review, and an AI tutor workflow.

## Repository Notes

- `Application/build-profile.json5` is intentionally ignored because it contains local signing paths and passwords.
- Copy `Application/build-profile.example.json5` to `Application/build-profile.json5` on a new machine, then fill local signing material.
- `Application/AppScope/resources/rawfile/agconnect-services.json` is intentionally ignored because it contains AG Connect API keys and client secrets.
- `CloudProgram/cloud-config.json` is intentionally ignored because it contains cloud project/account metadata.

## Build

Run from `Application/` after installing dependencies and restoring local signing / AG Connect files:

```powershell
$env:DEVECO_SDK_HOME = 'D:\Huawei\DevEco Studio\sdk'
$env:JAVA_HOME = 'D:\Huawei\DevEco Studio\jbr'
$env:PATH = 'D:\Huawei\DevEco Studio\jbr\bin;D:\Huawei\DevEco Studio\tools\ohpm\bin;' + $env:PATH
& 'D:\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat' assembleApp --no-daemon --stacktrace
```
