#include "PaperGameMode.h"
#include "PaperHero.h"
#include "PickupCoin.h"
#include "Engine/World.h"
#include "GameFramework/PlayerStart.h"
#include "PaperSpriteComponent.h"
#include "PaperSprite.h"
#include "Components/BoxComponent.h"

void APaperPlayerController::BeginPlay()
{
    Super::BeginPlay();
    bShowMouseCursor = false;
    SetInputMode(FInputModeGameOnly());
}

APaperEnemy::APaperEnemy()
{
    PrimaryActorTick.bCanEverTick = true;
    auto* Art = CreateDefaultSubobject<UPaperSpriteComponent>(TEXT("Patrol"));
    SetRootComponent(Art);
    Art->SetMobility(EComponentMobility::Movable);
    Art->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}

void APaperEnemy::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    Elapsed = FMath::Fmod(Elapsed + DeltaSeconds,6.f);
    SetActorLocation(FVector(Orbit::Patrol(Elapsed),-5,40));
}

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
    for (auto P : Orbit::Coins)
    {
        auto* Coin = World->SpawnActor<APickupCoin>(FVector(P.X,0,P.Z),FRotator::ZeroRotator);
        if (Coin) Coin->FindComponentByClass<UPaperSpriteComponent>()->SetSprite(
            LoadObject<UPaperSprite>(nullptr,TEXT("/Game/Orbit/SPR_Coin.SPR_Coin")));
    }
    auto* Enemy = World->SpawnActor<APaperEnemy>(FVector(4200,-5,40),FRotator::ZeroRotator);
    if (Enemy) Enemy->FindComponentByClass<UPaperSpriteComponent>()->SetSprite(
        LoadObject<UPaperSprite>(nullptr,TEXT("/Game/Orbit/SPR_Drone.SPR_Drone")));
}
