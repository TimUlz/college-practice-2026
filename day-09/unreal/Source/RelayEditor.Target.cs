using UnrealBuildTool;
public class RelayEditorTarget : TargetRules
{
    public RelayEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        ExtraModuleNames.Add("Relay");
    }
}
