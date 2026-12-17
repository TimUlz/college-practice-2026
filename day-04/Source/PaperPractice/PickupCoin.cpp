#include "PickupCoin.h"
#include "PaperHero.h"
#include "Components/SphereComponent.h"
#include "PaperSprite.h"
#include "PaperSpriteComponent.h"

APickupCoin::APickupCoin()
{
    auto* Zone = CreateDefaultSubobject<USphereComponent>(TEXT("Zone"));
    SetRootComponent(Zone);
    Zone->InitSphereRadius(32);
    Zone->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    Zone->SetCollisionResponseToAllChannels(ECR_Ignore);
    Zone->SetCollisionResponseToChannel(ECC_Pawn,ECR_Overlap);
    Zone->SetGenerateOverlapEvents(true);
    auto* Art = CreateDefaultSubobject<UPaperSpriteComponent>(TEXT("Sprite"));
    Art->SetupAttachment(Zone);
    Art->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}

void APickupCoin::NotifyActorBeginOverlap(AActor* OtherActor)
{
    Super::NotifyActorBeginOverlap(OtherActor);
    if (bTaken) return;
    if (auto* Hero = Cast<APaperHero>(OtherActor))
    {
        Hero->Collect(bTaken);
        SetActorEnableCollision(false);
        SetActorHiddenInGame(true);
    }
}

void APickupCoin::Activate(FVector At)
{
    SetActorLocation(At);
    bTaken=false;
    SetActorHiddenInGame(false);
    SetActorEnableCollision(true);
}
