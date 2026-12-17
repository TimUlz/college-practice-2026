#include "PaperEnemy.h"
#include "PaperHero.h"
#include "Components/SphereComponent.h"
#include "PaperSpriteComponent.h"
#include "HealthComponent.h"
#include "Kismet/GameplayStatics.h"
#include "NiagaraFunctionLibrary.h"
#include "NiagaraSystem.h"
#include "NiagaraComponent.h"
#include "Sound/SoundCue.h"

APaperEnemy::APaperEnemy()
{
    PrimaryActorTick.bCanEverTick=true;
    auto* Zone=CreateDefaultSubobject<USphereComponent>(TEXT("Contact"));
    SetRootComponent(Zone);
    Zone->InitSphereRadius(38);
    Zone->SetCollisionProfileName(TEXT("OverlapAllDynamic"));
    Art=CreateDefaultSubobject<UPaperSpriteComponent>(TEXT("Drone"));
    Art->SetupAttachment(Zone);
    Art->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Health=CreateDefaultSubobject<UHealthComponent>(TEXT("Hull"));
}
void APaperEnemy::BeginPlay()
{
    Super::BeginPlay();
    Origin=GetActorLocation();
    Health->OnDied.AddDynamic(this,&APaperEnemy::Die);
    Burst=LoadObject<UNiagaraSystem>(nullptr,TEXT("/Game/Orbit/NS_Impact.NS_Impact"));
    Cue=LoadObject<USoundCue>(nullptr,TEXT("/Game/Orbit/SC_Impact.SC_Impact"));
    ensure(Burst && Cue);
}
void APaperEnemy::Spark()
{
    if (Burst)
    {
        UNiagaraFunctionLibrary::SpawnSystemAtLocation(this,Burst,GetActorLocation()+FVector(0,20,0),
            FRotator::ZeroRotator,FVector(.55,.05,.55),true,true);
    }
    if (Cue) UGameplayStatics::SpawnSoundAtLocation(this,Cue,GetActorLocation(),FRotator::ZeroRotator,.7f,FMath::FRandRange(.67f,.9f));
}
void APaperEnemy::Hit()
{
    if (Health->CurrentHealth<=0) return;
    Flash=.15f;
    Spark();
    Health->ApplyDamage(50);
    UE_LOG(LogTemp,Display,TEXT("Orbit hit HP %.0f FX=%d audio=%d"),Health->CurrentHealth,Burst!=nullptr,Cue!=nullptr);
}
void APaperEnemy::Die()
{
    SetActorEnableCollision(false);
    SetActorTickEnabled(false);
    Art->SetVisibility(false);
    SetLifeSpan(.55f);
}
void APaperEnemy::Tick(float Seconds)
{
    Super::Tick(Seconds);
    T+=Seconds;
    Cooldown-=Seconds;
    Flash-=Seconds;
    SetActorLocation(Origin+FVector(92*FMath::Sin(1.6f*T),0,8*FMath::Sin(T*3)));
    Art->SetSpriteColor(Flash>0 ? FLinearColor(1,.15,.12) : FLinearColor::White);
    if (Cooldown>0) return;
    auto* Hero=Cast<APaperHero>(UGameplayStatics::GetPlayerPawn(this,0));
    if (Hero && IsOverlappingActor(Hero) && Hero->Hurt())
    {
        Cooldown=1;
        Spark();
    }
}
