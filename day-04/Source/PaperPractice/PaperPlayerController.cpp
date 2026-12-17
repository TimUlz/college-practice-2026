#include "PaperGameMode.h"
#include "PaperHero.h"
#include "PaperHUD.h"
#include "HealthComponent.h"
#include "Components/InputComponent.h"
#include "Kismet/GameplayStatics.h"

#if !UE_BUILD_SHIPPING
#include "Containers/Ticker.h"
#include "Engine/GameViewportClient.h"
#include "UnrealClient.h"
#include "RHIStats.h"
#include "EngineUtils.h"
#include "PaperEnemy.h"
#include "Misc/Paths.h"
#include "HAL/FileManager.h"

// Capture at the viewport, including UMG, without desktop recording.
static void OrbitProbe(APaperPlayerController* Owner)
{
    const bool Film=FParse::Param(FCommandLine::Get(),TEXT("OrbitFilm"));
    if (!Film && !FParse::Param(FCommandLine::Get(),TEXT("OrbitBench"))) return;
    FString Dir=FPaths::ConvertRelativePathToFull(FPaths::ProjectSavedDir()/(Film ? TEXT("Film") : TEXT("Probe")));
    IFileManager::Get().MakeDirectory(*Dir,true);
    TWeakObjectPtr<APaperPlayerController> Weak=Owner;
    FTSTicker::GetCoreTicker().AddTicker(FTickerDelegate::CreateLambda(
        [Weak,Dir,Film,N=0](float) mutable -> bool
    {
        auto* PC=Weak.Get();
        if (!PC) return false;
        auto* Hero=Cast<APaperHero>(PC->GetPawn());
        if (!Hero) return true;
        auto Shot=[&Dir](FString Name){
            FScreenshotRequest::RequestScreenshot(Dir/(Name+TEXT(".png")),true,false,false,FIntRect(),true);
        };
        auto Go=[Hero](double X,double Z){ Hero->SetActorLocation(FVector(X,0,Z)); };
        ++N;
        if (N==10) PC->ConsoleCommand(TEXT("DisableAllScreenMessages"));
        if (Film)
        {
            if (N<60) return true;
            const int F=N-60;
            const int K=F%720;
            if (K==1 && F>1) PC->Restart();
            if (K==64 || K==115) PC->TogglePause();
            if (K>135 && K<635)
            {
                double X=Hero->GetActorLocation().X;
                if (X<5350) Hero->AddMovementInput(FVector::XAxisVector, X<3800 ? .74 : .37);
                if ((X>615 && X<790) || (X>2500 && X<2700)) Hero->Jump();
                if (X>3650 && (F<720 || X>4240)) Hero->Attack();
            }
            if (K>=635 && K<706) Hero->AddMovementInput(-FVector::XAxisVector,.5);
            if (F>=1440) { FPlatformMisc::RequestExit(false); return false; }
            Shot(FString::Printf(TEXT("f%04d"),F));
            return true;
        }
        if (N==80) Shot(TEXT("start"));
        if (N==100 || N==145) PC->TogglePause();
        if (N==123) Shot(TEXT("pause"));
        if (N==160)
        {
            PC->ConsoleCommand(TEXT("stat unit"));
            PC->ConsoleCommand(TEXT("stat scenerendering"));
        }
        if (N==360) Go(1320,250);
        if (N==385) Go(2910,280);
        if (N==575) Go(3180,290);
        if (N==595) Go(3950,53);
        if (N==612) Go(4070,52);
        if (N==625 || N==690 || N==755)
            for (TActorIterator<APaperEnemy> It(PC->GetWorld());It;++It) It->Spark();
        for (int I=0;I<3;++I)
        {
            const int Frame=N-250-I*210;
            if (Frame>=0 && Frame<90)
            {
                auto* V=PC->GetWorld()->GetGameViewport();
                if (auto* S=V->GetStatUnitData())
                    UE_LOG(LogTemp,Display,TEXT("StatSample,%d,%.4f,%.4f,%.4f,%.4f,%d,%d"),I,
                        S->FrameTime,S->GameThreadTime,S->RenderThreadTime,S->GPUFrameTime[0],
                        GNumDrawCallsRHI[0],GNumPrimitivesDrawnRHI[0]);
            }
            if (Frame==95) Shot(FString::Printf(TEXT("stats%d"),I));
        }
        if (N==780)
        {
            PC->ConsoleCommand(TEXT("stat none"));
            Go(3780,52);
        }
        if (N==785) Hero->Health->Heal(75);
        if (N==803 || N==855)
        {
            for (TActorIterator<APaperEnemy> It(PC->GetWorld());It;++It)
                if (It->GetActorLocation().X<4100) Go(It->GetActorLocation().X-98,52);
            Hero->Attack();
        }
        if (N==811) Shot(TEXT("fight"));
        if (N==898) Go(5170,65);
        if (N==918) Shot(TEXT("finish"));
        if (N==940) PC->Restart();
        if (N==980) Go(1320,250);
        if (N==1000)
        {
            UE_LOG(LogTemp,Display,TEXT("Orbit reset HP=%.0f coins=%d"),Hero->Health->CurrentHealth,Hero->GetCoins());
            Hero->Health->ApplyDamage(100);
        }
        if (N==1010) Shot(TEXT("death"));
        if (N>1015 && Hero->Health->CurrentHealth>0)
        {
            UE_LOG(LogTemp,Display,TEXT("Orbit respawn HP=%.0f coins=%d"),Hero->Health->CurrentHealth,Hero->GetCoins());
            FPlatformMisc::RequestExit(false); return false;
        }
        if (N>1550) { FPlatformMisc::RequestExit(false); return false; }
        return true;
    }));
}
#endif

void APaperPlayerController::BeginPlay()
{
    Super::BeginPlay();
    if (!IsLocalController()) return;
    auto* Class=LoadClass<UPaperHUD>(nullptr,TEXT("/Game/Orbit/WBP_HUD.WBP_HUD_C"));
    if (!ensure(Class)) return;
    HUDWidget=CreateWidget<UPaperHUD>(this,Class);
    HUDWidget->AddToViewport();
    HUDWidget->Attach(Cast<APaperHero>(GetPawn()));
#if !UE_BUILD_SHIPPING
    OrbitProbe(this);
#endif
    bShowMouseCursor=true;
    SetInputMode(FInputModeGameAndUI().SetHideCursorDuringCapture(false));
}
void APaperPlayerController::OnPossess(APawn* InPawn)
{
    Super::OnPossess(InPawn);
    if (HUDWidget) HUDWidget->Attach(Cast<APaperHero>(InPawn));
}
void APaperPlayerController::SetupInputComponent()
{
    Super::SetupInputComponent();
    for (auto Key : {EKeys::P,EKeys::Escape,EKeys::Gamepad_Special_Right})
        InputComponent->BindKey(Key,IE_Pressed,this,&APaperPlayerController::TogglePause).bExecuteWhenPaused=true;
    InputComponent->BindKey(EKeys::R,IE_Pressed,this,&APaperPlayerController::Restart);
}
void APaperPlayerController::Restart()
{
    if (auto* GM=GetWorld()->GetAuthGameMode<APaperGameMode>()) GM->RestartStage();
}
void APaperPlayerController::TogglePause()
{
    auto* Pilot=Cast<APaperHero>(GetPawn());
    if (!Pilot || Pilot->Health->CurrentHealth<=0 || !HUDWidget) return;
    bool Pause=!UGameplayStatics::IsGamePaused(this);
    if (UGameplayStatics::SetGamePaused(this,Pause))
    {
        HUDWidget->ShowPause(Pause);
        UE_LOG(LogTemp,Display,TEXT("Orbit pause %d"),Pause);
    }
}
