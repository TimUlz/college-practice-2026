#include "PaperGameMode.h"
#include "PaperHero.h"
#include "PickupCoin.h"
#include "Engine/World.h"
#include "GameFramework/PlayerStart.h"
#include "PaperSpriteComponent.h"
#include "PaperSprite.h"
#include "Components/BoxComponent.h"

#include "PaperEnemy.h"
#include "Kismet/GameplayStatics.h"
#include "EngineUtils.h"
#include "TimerManager.h"

APaperGameMode::APaperGameMode()
{
    DefaultPawnClass = APaperHero::StaticClass();
    PlayerControllerClass = APaperPlayerController::StaticClass();
}

void APaperGameMode::InitGame(const FString& Map, const FString& Options, FString& Error)
{
    Super::InitGame(Map,Options,Error);
    auto* World = GetWorld();
    if (auto* HeroBP = LoadClass<APaperHero>(nullptr,TEXT("/Game/Orbit/BP_Hero.BP_Hero_C")))
        DefaultPawnClass = HeroBP;
    else
    {
        UE_LOG(LogTemp,Error,TEXT("Run PreparePaper before Play. See README.md"));
        return;
    }
    World->SpawnActor<APlayerStart>(FVector(280,0,54),FRotator::ZeroRotator);
    auto* Tile = LoadObject<UPaperSprite>(nullptr,TEXT("/Game/Orbit/SPR_Tile.SPR_Tile"));
    auto Block = [World,Tile](float X,float Top,float Width,float Height)
    {
        auto* Actor = World->SpawnActor<AActor>();
        auto* Box = NewObject<UBoxComponent>(Actor);
        Actor->SetRootComponent(Box);
        Box->SetBoxExtent(FVector(Width/2,80,Height/2));
        Box->SetCollisionProfileName(TEXT("BlockAll"));
        Box->SetWorldLocation(FVector(X,0,Top-Height/2));
        Box->RegisterComponent();
        const int32 Count = FMath::Max(1,FMath::RoundToInt(Width/80));
        for (int32 I=0; I<Count; ++I)
        {
            auto* Sprite = NewObject<UPaperSpriteComponent>(Actor);
            Sprite->SetupAttachment(Box);
            Sprite->SetCollisionEnabled(ECollisionEnabled::NoCollision);
            Sprite->SetSprite(Tile);
            Sprite->SetRelativeScale3D(FVector(Width/(Count*80.f),1,Height/80));
            Sprite->SetRelativeLocation(FVector(-Width/2+(I+0.5f)*Width/Count,0,0));
            Sprite->RegisterComponent();
        }
    };
    Block(Orbit::End/2,0,Orbit::End,240);
    for (auto Platform : Orbit::Platforms) Block(Platform.X,Platform.Top,Platform.Width,80);
    Block(-40,900,80,1000);
    Block(Orbit::End+40,900,80,1000);
    auto* Scene=World->SpawnActor<AActor>();
    auto* Art=NewObject<UPaperSpriteComponent>(Scene);
    Scene->SetRootComponent(Art);
    Art->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Art->SetSprite(LoadObject<UPaperSprite>(nullptr,TEXT("/Game/Orbit/SPR_Sky.SPR_Sky")));
    Art->SetWorldLocation(FVector(2880,-150,320));
    Art->SetWorldScale3D(FVector(4,1,4));
    Art->RegisterComponent();
    for (int32 I=0;I<3;++I)
    {
        auto* Coin=World->SpawnActor<APickupCoin>();
        Coin->FindComponentByClass<UPaperSpriteComponent>()->SetSprite(
            LoadObject<UPaperSprite>(nullptr,TEXT("/Game/Orbit/SPR_Coin.SPR_Coin")));
        Coins.Add(Coin);
    }
    RestartStage();
}
AActor* APaperGameMode::ChoosePlayerStart_Implementation(AController* Player)
{
    for (TActorIterator<APlayerStart> It(GetWorld());It;++It)
        if (FMath::Abs(It->GetActorLocation().X-280)<1) return *It;
    return Super::ChoosePlayerStart_Implementation(Player);
}
void APaperGameMode::HandleHeroDeath()
{
    GetWorldTimerManager().SetTimer(RestartTimer,this,&APaperGameMode::RestartStage,1.5f,false);
}
void APaperGameMode::RestartStage()
{
    GetWorldTimerManager().ClearTimer(RestartTimer);
    UWorld* World=GetWorld();
    for (TActorIterator<APaperEnemy> It(World);It;++It) It->Destroy();
    if (auto* PC=World->GetFirstPlayerController())
    {
        if (APawn* Old=PC->GetPawn())
        {
            PC->UnPossess();
            Old->Destroy();
            RestartPlayer(PC);
        }
    }
    for (int32 I=0;I<Coins.Num();++I)
        Coins[I]->Activate(FVector(Orbit::Coins[I].X,0,Orbit::Coins[I].Z));
    for (int32 Index=0;Index<5;++Index)
    {
        auto* Enemy=World->SpawnActor<APaperEnemy>(FVector(3940+Index*260,0,49),FRotator::ZeroRotator);
        Enemy->FindComponentByClass<UPaperSpriteComponent>()->SetSprite(
            LoadObject<UPaperSprite>(nullptr,TEXT("/Game/Orbit/SPR_Drone.SPR_Drone")));
    }
    UE_LOG(LogTemp,Display,TEXT("Orbit stage coins=%d enemies=5"),Coins.Num());
}
