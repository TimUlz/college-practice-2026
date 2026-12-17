#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/PlayerController.h"
#include "PaperGameMode.generated.h"

UCLASS()
class PAPERPRACTICE_API APaperPlayerController : public APlayerController
{
    GENERATED_BODY()
public:
    virtual void BeginPlay() override;
    virtual void OnPossess(APawn* InPawn) override;
    virtual void SetupInputComponent() override;
    UFUNCTION(BlueprintCallable,Category="Orbit") void TogglePause();
    void Restart();
private:
    UPROPERTY() TObjectPtr<class UPaperHUD> HUDWidget;
};

UCLASS()
class PAPERPRACTICE_API APaperGameMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    APaperGameMode();
    virtual void InitGame(const FString& Map, const FString& Options, FString& Error) override;
    virtual AActor* ChoosePlayerStart_Implementation(AController* Player) override;
    void HandleHeroDeath();
    void RestartStage();
private:
    FTimerHandle RestartTimer;
    UPROPERTY() TArray<TObjectPtr<class APickupCoin>> Coins;
};
