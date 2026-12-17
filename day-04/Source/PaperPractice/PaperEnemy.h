#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "PaperEnemy.generated.h"

UCLASS()
class PAPERPRACTICE_API APaperEnemy : public AActor
{
    GENERATED_BODY()
public:
    APaperEnemy();
    virtual void BeginPlay() override;
    virtual void Tick(float Seconds) override;
    void Hit();
    void Spark();
    UPROPERTY(VisibleAnywhere,BlueprintReadOnly,Category="Orbit") TObjectPtr<class UHealthComponent> Health;
private:
    UPROPERTY() TObjectPtr<class UPaperSpriteComponent> Art;
    UPROPERTY() TObjectPtr<class UNiagaraSystem> Burst;
    UPROPERTY() TObjectPtr<class USoundCue> Cue;
    FVector Origin;
    float T=0, Cooldown=0, Flash=0;
    UFUNCTION() void Die();
};
