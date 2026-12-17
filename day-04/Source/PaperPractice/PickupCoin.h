#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "PickupCoin.generated.h"

UCLASS()
class PAPERPRACTICE_API APickupCoin : public AActor
{
    GENERATED_BODY()
public:
    APickupCoin();
    virtual void NotifyActorBeginOverlap(AActor* OtherActor) override;
    void Activate(FVector At);
private:
    bool bTaken = false;
};
