#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "OrbitRules.h"
#include "PaperAnimSet.h"
#include "PaperHero.generated.h"

class UPaperFlipbook;
class UPaperFlipbookComponent;
class UInputAction;
class UInputMappingContext;
class UCameraComponent;
class UHealthComponent;
struct FInputActionValue;

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOrbitScore,int32,Points);

UCLASS()
class PAPERPRACTICE_API APaperHero : public ACharacter
{
    GENERATED_BODY()
public:
    APaperHero();
    virtual void BeginPlay() override;
    virtual void Tick(float DeltaSeconds) override;
    virtual void SetupPlayerInputComponent(UInputComponent* Input) override;
    virtual void OnMovementModeChanged(EMovementMode Previous, uint8 Custom) override;
    virtual void CalcCamera(float DeltaTime,FMinimalViewInfo& Out) override;
    void Collect(bool& Taken);
    bool Hurt();
    UFUNCTION(BlueprintCallable,Category="Orbit") void Attack();
    UPROPERTY(BlueprintAssignable,Category="Orbit") FOrbitScore OnScore;
    UPROPERTY(EditDefaultsOnly,BlueprintReadOnly,Category="Orbit") FPaperAnimSet Anims;
    UFUNCTION(BlueprintImplementableEvent,Category="Orbit") void OnCrystal(int32 Total);
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UHealthComponent> Health;
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UPaperFlipbookComponent> Visual;
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UCameraComponent> Camera;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UInputAction> MoveAction;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UInputAction> JumpAction;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UInputMappingContext> Context;
    UFUNCTION(BlueprintPure, Category="Orbit")
    int32 GetCoins() const { return Wallet.Count; }
private:
    float Facing=1, Cooldown=0, Invincible=0;
    FTimerHandle Swing;
    void Strike();
    UFUNCTION() void Die();
    Orbit::Wallet Wallet;
    FTimerHandle GraceTimer;
    bool bUsedJump = false;
    void Move(const FInputActionValue& Value);
    void TryJump();
    void EndGrace();
};
