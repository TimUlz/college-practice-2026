using UnrealBuildTool;

public class PaperPracticeTarget : TargetRules
{
    public PaperPracticeTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        ExtraModuleNames.Add("PaperPractice");
    }
}
