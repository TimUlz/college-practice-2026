using UnrealBuildTool;
public class RelayTarget : TargetRules
{
    public RelayTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        ExtraModuleNames.Add("Relay");
    }
}
