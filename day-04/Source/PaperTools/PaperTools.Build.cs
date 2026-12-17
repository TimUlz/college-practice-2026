using UnrealBuildTool;

public class PaperTools : ModuleRules
{
    public PaperTools(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new[] {
            "Core", "CoreUObject", "Engine", "InputCore", "EnhancedInput", "Paper2D", "UnrealEd", "PaperPractice", "AssetRegistry", "Kismet", "UMG", "UMGEditor", "Slate", "SlateCore", "Niagara"
        });
    }
}
