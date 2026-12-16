#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "HealthComponent.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(FHealthUpdate, float, Current, float, Maximum);
DECLARE_DYNAMIC_MULTICAST_DELEGATE(FHeroDeath);

UCLASS(ClassGroup=(Orbit), meta=(BlueprintSpawnableComponent))
class PAPERPRACTICE_API UHealthComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Health", meta=(ClampMin="1"))
    float MaxHealth = 100;
    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category="Health")
    float CurrentHealth = 100;
    UPROPERTY(BlueprintAssignable, Category="Health")
    FHealthUpdate OnHealthChanged;
    UPROPERTY(BlueprintAssignable, Category="Health")
    FHeroDeath OnDied;
    UFUNCTION(BlueprintCallable, Category="Health")
    void ApplyDamage(float Amount);
    UFUNCTION(BlueprintCallable, Category="Health")
    void Heal(float Amount);
    UFUNCTION(BlueprintPure, Category="Health")
    float GetHealthPercent() const { return MaxHealth > 0 ? CurrentHealth / MaxHealth : 0; }
protected:
    virtual void BeginPlay() override;
};
