using UnrealBuildTool;

public class PaperPracticeEditorTarget : TargetRules
{
    public PaperPracticeEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        ExtraModuleNames.Add("PaperPractice");
        ExtraModuleNames.Add("PaperTools");
    }
}
