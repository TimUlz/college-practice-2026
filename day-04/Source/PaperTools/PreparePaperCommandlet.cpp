#include "PreparePaperCommandlet.h"
#include "../PaperPractice/PaperHero.h"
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

#include "../PaperPractice/PaperHUD.h"
#include "WidgetBlueprint.h"
#include "WidgetBlueprintFactory.h"
#include "Blueprint/WidgetTree.h"
#include "Components/CanvasPanel.h"
#include "Components/CanvasPanelSlot.h"
#include "Components/TextBlock.h"
#include "Components/Button.h"
#include "Components/ProgressBar.h"
#include "Sound/SoundWave.h"
#include "Sound/SoundNodeWavePlayer.h"
#include "Sound/SoundCue.h"
#include "NiagaraSystem.h"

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

    bool HUD()
    {
        auto* Factory=NewObject<UWidgetBlueprintFactory>();
        Factory->ParentClass=UPaperHUD::StaticClass();
        UFactory* Base=Factory;
        auto* BP=Cast<UWidgetBlueprint>(Base->FactoryCreateNew(UWidgetBlueprint::StaticClass(),
            CreatePackage(TEXT("/Game/Orbit/WBP_HUD")),TEXT("WBP_HUD"),RF_Public|RF_Standalone,nullptr,GWarn));
        if (!BP) return false;
        UWidgetTree* Tree=BP->WidgetTree;
        auto* Panel=Tree->ConstructWidget<UCanvasPanel>();
        Tree->RootWidget=Panel;
        auto Place=[Panel](UWidget* W,float X,float Y,float Width,float Height,float AX=0,float AY=0)
        {
            auto* Slot=Panel->AddChildToCanvas(W);
            Slot->SetAnchors(FAnchors(AX,AY));
            Slot->SetAlignment({AX,AY});
            Slot->SetPosition({X,Y});
            Slot->SetSize({Width,Height});
        };
        auto Text=[Tree](FName Name,const TCHAR* Value,int32 Size,FLinearColor Color)
        {
            auto* T=Tree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass(),Name);
            T->SetText(FText::FromString(Value));
            auto Font=T->GetFont();
            Font.Size=Size;
            T->SetFont(Font);
            T->SetColorAndOpacity(FSlateColor(Color));
            T->SetShadowOffset({1,2});
            T->SetShadowColorAndOpacity({.01f,.015f,.04f,1});
            T->SetJustification(ETextJustify::Center);
            T->SetVisibility(ESlateVisibility::HitTestInvisible);
            return T;
        };
        const auto Mint=FLinearColor(.19,.97,.78);
        Place(Text(TEXT("HealthText"),TEXT("HP"),21,FLinearColor::White),42,36,260,44);
        Place(Tree->ConstructWidget<UProgressBar>(UProgressBar::StaticClass(),TEXT("HealthBar")),42,84,260,20);
        Place(Text(TEXT("ScoreText"),TEXT("00 / 03"),24,FLinearColor(1,.69,.15)),0,44,480,64,.5);
        auto* Button=Tree->ConstructWidget<UButton>(UButton::StaticClass(),TEXT("PauseButton"));
        Button->SetBackgroundColor(FLinearColor(.04,.12,.23));
        Button->AddChild(Text(TEXT("PauseLabel"),TEXT("P"),18,Mint));
        Place(Button,-42,36,244,64,1);
        Place(Text(TEXT("Banner"),TEXT(""),40,FLinearColor::White),0,-108,1650,90,.5,.5);
        Place(Text(TEXT("Keys"),TEXT("A  D    /    ХОД          SPACE    /    ПРЫЖОК          J    /    УДАР          R    /    ЗАНОВО"),17,Mint),0,-32,1450,42,.5,1);
        FKismetEditorUtilities::CompileBlueprint(BP);
        return BP->Status!=BS_Error && Save(BP);
    }

    bool Effects()
    {
        auto* Source=LoadObject<UNiagaraSystem>(nullptr,TEXT("/Niagara/DefaultAssets/Templates/Systems/RadialBurst.RadialBurst"));
        auto* Wave=LoadObject<USoundWave>(nullptr,TEXT("/Engine/EngineSounds/1kSineTonePing.1kSineTonePing"));
        if (!Source || !Wave) return false;
        auto* System=DuplicateObject<UNiagaraSystem>(Source,CreatePackage(TEXT("/Game/Orbit/NS_Impact")),TEXT("NS_Impact"));
        System->SetFlags(RF_Public|RF_Standalone);
        if (!Save(System)) return false;
        auto* Cue=Asset<USoundCue>(TEXT("SC_Impact"));
        Cue->CreateGraph();
        auto* Player=Cue->ConstructSoundNode<USoundNodeWavePlayer>(USoundNodeWavePlayer::StaticClass(),false);
        Player->SetSoundWave(Wave);
        Cue->FirstNode=Player;
        Cue->LinkGraphNodesFromSoundNodes();
        Cue->PostEditChange();
        return Save(Cue);
    }

    UTexture2D* Paint(const FString& Name,int W,int H,const TArray<FColor>& Pixels)
    {
        auto* Texture=Asset<UTexture2D>(TEXT("T_")+Name);
        Texture->Source.Init(W,H,1,1,TSF_BGRA8,reinterpret_cast<const uint8*>(Pixels.GetData()));
        Texture->Filter=TF_Nearest;
        Texture->MipGenSettings=TMGS_NoMipmaps;
        Texture->CompressionSettings=TC_EditorIcon;
        Texture->NeverStream=true;
        Texture->PostEditChange();
        return Save(Texture) ? Texture : nullptr;
    }
    UPaperSprite* Slice(const FString& Name,UTexture2D* Texture,int X,int Y,int W,int H)
    {
        if (!Texture) return nullptr;
        auto* Result=Asset<UPaperSprite>(TEXT("SPR_")+Name);
        FSpriteAssetInitParameters Init;
        Init.SetTextureAndFill(Texture);
        Init.Offset=FIntPoint(X,Y);
        Init.Dimension=FIntPoint(W,H);
        Init.SetPixelsPerUnrealUnit(1.f);
        Result->InitializeSprite(Init,true);
        return Save(Result) ? Result : nullptr;
    }
    bool Backdrop()
    {
        TArray<FColor> Pixels;
        FRandomStream Stars(401);
        for (int Y=0;Y<270;++Y)
        for (int X=0;X<1440;++X)
        {
            int H=Y/6;
            FColor Color(11+H,15+H,44+H*2);
            if (Stars.FRand()<.004f) Color=FColor(114,184,218);
            int DX=(X+120)%480-360,DY=Y-90;
            int R=DX*DX+DY*DY;
            if (R<48*48) Color=FColor(255,154+DY,127-DY);
            if (R<45*45 && DX+DY>16) Color=FColor(219,88,124);
            if (FMath::Abs(DY*5+DX)<12 && FMath::Abs(DX)<77 && (R>=48*48 || DX<14))
                Color=FColor(255,223,150);
            if (Y>168+FMath::Abs(X%109-54)*.6) Color=FColor(42,54,112);
            if (Y>196+FMath::Abs((X+45)%83-41)*.42) Color=FColor(25,36,78);
            Pixels.Add(Color);
        }
        return Slice(TEXT("Sky"),Paint(TEXT("Sky"),1440,270,Pixels),0,0,1440,270)!=nullptr;
    }
    bool Sheet(bool Separate,TMap<FString,UPaperSprite*>& Frames)
    {
        const FColor Palette[] = {FColor::FromHex(TEXT("00000000")),FColor::FromHex(TEXT("13233cff")),FColor::FromHex(TEXT("edf7ffff")),FColor::FromHex(TEXT("7d9bb8ff")),FColor::FromHex(TEXT("ff8653ff")),FColor::FromHex(TEXT("54f1d4ff")),FColor::FromHex(TEXT("ffcb58ff")),FColor::FromHex(TEXT("fff0b0ff")),FColor::FromHex(TEXT("ef597aff")),FColor::FromHex(TEXT("304a6aff"))};

        TArray<FColor> Atlas;
        Atlas.Init(FColor(0,0,0,0),512*512);
        TArray<FString> Names={TEXT("IdleA"),TEXT("IdleB"),TEXT("RunA"),TEXT("RunB"),TEXT("Jump"),
            TEXT("Tile"),TEXT("Coin"),TEXT("Drone"),TEXT("Attack"),TEXT("Hit"),TEXT("Death"),TEXT("Fall")};
        auto Size=[](int I){return I==6 ? 64 : (I==5 || I==7 ? 80 : 96);};
        for (int I=0;I<Names.Num();++I)
        {
            TArray<FString> Rows;
            const auto File=FPaths::ProjectDir()/TEXT("Art")/(Names[I]+TEXT(".txt"));
            if (!FFileHelper::LoadFileToStringArray(Rows,*File) || Rows.Num()!=16) return false;
            TArray<FColor> Pixels;
            const int S=Size(I);
            for (int Y=0;Y<S;++Y)
            for (int X=0;X<S;++X)
            {
                const auto& Row=Rows[Y*16/S];
                if (Row.Len()!=16) return false;
                int Index=Row[X*16/S]-'0';
                if (Index<0 || Index>9) return false;
                Atlas[(I/4*128+Y)*512+I%4*128+X]=Palette[Index];
                Pixels.Add(Palette[Index]);
            }
            if (Separate) Frames.Add(Names[I],Slice(Names[I],Paint(Names[I],S,S,Pixels),0,0,S,S));
        }
        if (!Separate)
        {
            auto* Texture=Paint(TEXT("Atlas"),512,512,Atlas);
            for (int I=0;I<Names.Num();++I)
                Frames.Add(Names[I],Slice(Names[I],Texture,I%4*128,I/4*128,Size(I),Size(I)));
        }
        for (auto& Pair:Frames) if (!Pair.Value) return false;
        return true;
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
    TMap<FString,UPaperSprite*> Frames;
    if (!Sheet(Params.Contains(TEXT("Separate")),Frames) || !Backdrop()) return 2;
    if (!HUD()) return 10;
    if (!Effects()) return 11;
    auto* IdleA=Frames[TEXT("IdleA")];
    auto* IdleB=Frames[TEXT("IdleB")];
    auto* RunA=Frames[TEXT("RunA")];
    auto* RunB=Frames[TEXT("RunB")];
    auto* Jump=Frames[TEXT("Jump")];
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
    Hero->Anims.Idle = Idle;
    Hero->Anims.Run = Run;
    Hero->Anims.Jump = Air;
    Hero->Anims.Attack=Animation(TEXT("FB_Attack"),Frames[TEXT("Attack")],Frames[TEXT("Attack")],6);
    Hero->Anims.Fall=Animation(TEXT("FB_Fall"),Frames[TEXT("Fall")],Frames[TEXT("Fall")],6);
    Hero->Anims.Death=Animation(TEXT("FB_Death"),Frames[TEXT("Death")],Frames[TEXT("Death")],6);
    Hero->Anims.Hit=Animation(TEXT("FB_Hit"),Frames[TEXT("Hit")],Frames[TEXT("Hit")],6);
    Hero->MoveAction = Move;
    Hero->JumpAction = Hop;
    Hero->Context = Map;
    return Save(BP) ? 0 : 8;
}
