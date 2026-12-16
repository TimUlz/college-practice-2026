#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "OrbitRules.h"
#include "PaperHero.generated.h"

class UPaperFlipbook;
class UPaperFlipbookComponent;
class UInputAction;
class UInputMappingContext;
class UCameraComponent;
class UHealthComponent;
struct FInputActionValue;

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
    void Collect(bool& Taken);
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UHealthComponent> Health;
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UPaperFlipbookComponent> Visual;
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UCameraComponent> Camera;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UPaperFlipbook> Idle;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UPaperFlipbook> Run;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UPaperFlipbook> Air;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UInputAction> MoveAction;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UInputAction> JumpAction;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Orbit")
    TObjectPtr<UInputMappingContext> Context;
    UFUNCTION(BlueprintPure, Category="Orbit")
    int32 GetCoins() const { return Wallet.Count; }
private:
    Orbit::Wallet Wallet;
    FTimerHandle GraceTimer;
    bool bUsedJump = false;
    void Move(const FInputActionValue& Value);
    void TryJump();
    void EndGrace();
};
