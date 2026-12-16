#include "PreparePaperCommandlet.h"
#include "PaperHero.h"
#include "AssetRegistry/AssetRegistryModule.h"
#include "Engine/Texture2D.h"
#include "Engine/Blueprint.h"
#include "Engine/BlueprintGeneratedClass.h"
#include "Kismet2/KismetEditorUtilities.h"
#include "PaperSprite.h"
#include "PaperFlipbook.h"
#include "SpriteEditorOnlyTypes.h"
#include "InputAction.h"
#include "InputMappingContext.h"
#include "InputModifiers.h"
#include "Misc/PackageName.h"
#include "UObject/SavePackage.h"
#include "HAL/FileManager.h"
#include "Misc/FileHelper.h"
#include "Misc/Paths.h"

IMPLEMENT_MODULE(FDefaultModuleImpl,PaperTools);

namespace
{
    template<class T> T* Asset(const FString& Name)
    {
        auto* Package = CreatePackage(*(FString(TEXT("/Game/Orbit/"))+Name));
        return NewObject<T>(Package,FName(*Name),RF_Public|RF_Standalone);
    }

    bool Save(UObject* Object)
    {
        auto* Package = Object->GetOutermost();
        FAssetRegistryModule::AssetCreated(Object);
        Object->MarkPackageDirty();
        FSavePackageArgs Args;
        Args.TopLevelFlags = RF_Public|RF_Standalone;
        const FString File = FPackageName::LongPackageNameToFilename(Package->GetName(),FPackageName::GetAssetPackageExtension());
        return UPackage::SavePackage(Package,Object,*File,Args);
    }

    UPaperSprite* Sprite(const FString& Name, int32 Size)
    {
        const FColor Palette[] = {FColor::FromHex(TEXT("00000000")),FColor::FromHex(TEXT("13233cff")),FColor::FromHex(TEXT("edf7ffff")),FColor::FromHex(TEXT("7d9bb8ff")),FColor::FromHex(TEXT("ff8653ff")),FColor::FromHex(TEXT("54f1d4ff")),FColor::FromHex(TEXT("ffcb58ff")),FColor::FromHex(TEXT("fff0b0ff")),FColor::FromHex(TEXT("ef597aff")),FColor::FromHex(TEXT("304a6aff"))};
        TArray<FString> Rows;
        const FString File = FPaths::ProjectDir()/TEXT("Art")/(Name+TEXT(".txt"));
        if (!FFileHelper::LoadFileToStringArray(Rows,*File) || Rows.Num()!=16) return nullptr;
        TArray<FColor> Pixels;
        for (int32 Y=0; Y<Size; ++Y)
        {
            const FString& Row = Rows[Y*16/Size];
            if (Row.Len()!=16) return nullptr;
            for (int32 X=0; X<Size; ++X)
            {
                const int32 Index = Row[X*16/Size]-'0';
                if (Index<0 || Index>9) return nullptr;
                Pixels.Add(Palette[Index]);
            }
        }
        auto* Texture = Asset<UTexture2D>(TEXT("T_")+Name);
        Texture->Source.Init(Size,Size,1,1,TSF_BGRA8,reinterpret_cast<const uint8*>(Pixels.GetData()));
        Texture->Filter = TF_Nearest;
        Texture->MipGenSettings = TMGS_NoMipmaps;
        Texture->CompressionSettings = TC_EditorIcon;
        Texture->NeverStream = true;
        Texture->PostEditChange();
        if (!Save(Texture)) return nullptr;
        auto* Result = Asset<UPaperSprite>(TEXT("SPR_")+Name);
        FSpriteAssetInitParameters Init;
        Init.SetTextureAndFill(Texture);
        Init.SetPixelsPerUnrealUnit(1.f);
        Result->InitializeSprite(Init,true);
        return Save(Result) ? Result : nullptr;
    }

    UPaperFlipbook* Animation(const FString& Name,UPaperSprite* First,UPaperSprite* Second,float FPS)
    {
        auto* Book = Asset<UPaperFlipbook>(Name);
        {
            FScopedFlipbookMutator Edit(Book);
            Edit.FramesPerSecond = FPS;
            for (auto* S : {First,Second})
            {
                FPaperFlipbookKeyFrame Frame;
                Frame.Sprite = S;
                Frame.FrameRun = 1;
                Edit.KeyFrames.Add(Frame);
            }
        }
        return Save(Book) ? Book : nullptr;
    }
}

UPreparePaperCommandlet::UPreparePaperCommandlet()
{
    IsClient = false;
    IsServer = false;
    IsEditor = true;
    LogToConsole = true;
}

int32 UPreparePaperCommandlet::Main(const FString& Params)
{
    const FString Folder = FPaths::ProjectContentDir()/TEXT("Orbit");
    IFileManager::Get().MakeDirectory(*Folder,true);
    TArray<FString> Existing;
    IFileManager::Get().FindFiles(Existing,*(Folder/TEXT("*.uasset")),true,false);
    if (!Existing.IsEmpty())
    {
        UE_LOG(LogTemp,Error,TEXT("Content/Orbit contains assets. I will not overwrite them."));
        return 1;
    }
    auto* IdleA = Sprite(TEXT("IdleA"),96);
    auto* IdleB = Sprite(TEXT("IdleB"),96);
    auto* RunA = Sprite(TEXT("RunA"),96);
    auto* RunB = Sprite(TEXT("RunB"),96);
    auto* Jump = Sprite(TEXT("Jump"),96);
    if (!IdleA || !IdleB || !RunA || !RunB || !Jump || !Sprite(TEXT("Tile"),80)
        || !Sprite(TEXT("Coin"),64) || !Sprite(TEXT("Drone"),80)) return 2;
    auto* Idle = Animation(TEXT("FB_Idle"),IdleA,IdleB,2);
    auto* Run = Animation(TEXT("FB_Run"),RunA,RunB,9);
    auto* Air = Animation(TEXT("FB_Jump"),Jump,Jump,1);
    if (!Idle || !Run || !Air) return 3;

    auto* Move = Asset<UInputAction>(TEXT("IA_Move"));
    Move->ValueType = EInputActionValueType::Axis2D;
    auto* Hop = Asset<UInputAction>(TEXT("IA_Jump"));
    Hop->ValueType = EInputActionValueType::Boolean;
    if (!Save(Move) || !Save(Hop)) return 4;
    auto* Map = Asset<UInputMappingContext>(TEXT("IMC_Default"));
    Map->MapKey(Move,EKeys::D);
    Map->MapKey(Move,EKeys::A).Modifiers.Add(NewObject<UInputModifierNegate>(Map));
    for (FKey Key : {EKeys::W,EKeys::S})
    {
        auto& Mapping = Map->MapKey(Move,Key);
        auto* Swap = NewObject<UInputModifierSwizzleAxis>(Map);
        Swap->Order = EInputAxisSwizzle::YXZ;
        Mapping.Modifiers.Add(Swap);
        if (Key == EKeys::S) Mapping.Modifiers.Add(NewObject<UInputModifierNegate>(Map));
    }
    auto* Dead = NewObject<UInputModifierDeadZone>(Map);
    Dead->LowerThreshold = 0.2f;
    Map->MapKey(Move,EKeys::Gamepad_Left2D).Modifiers.Add(Dead);
    Map->MapKey(Hop,EKeys::SpaceBar);
    Map->MapKey(Hop,EKeys::Gamepad_FaceButton_Bottom);
    if (!Save(Map)) return 5;

    auto* Package = CreatePackage(TEXT("/Game/Orbit/BP_Hero"));
    auto* BP = FKismetEditorUtilities::CreateBlueprint(APaperHero::StaticClass(),Package,
        FName(TEXT("BP_Hero")),BPTYPE_Normal,UBlueprint::StaticClass(),UBlueprintGeneratedClass::StaticClass());
    if (!BP) return 6;
    FKismetEditorUtilities::CompileBlueprint(BP);
    if (!BP->GeneratedClass) return 7;
    auto* Hero = BP->GeneratedClass->GetDefaultObject<APaperHero>();
    Hero->Idle = Idle;
    Hero->Run = Run;
    Hero->Air = Air;
    Hero->MoveAction = Move;
    Hero->JumpAction = Hop;
    Hero->Context = Map;
    return Save(BP) ? 0 : 8;
}
