#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/PlayerController.h"
#include "PaperGameMode.generated.h"

UCLASS()
class PAPERPRACTICE_API APaperPlayerController : public APlayerController
{
    GENERATED_BODY()
    virtual void BeginPlay() override;
};

UCLASS()
class PAPERPRACTICE_API APaperEnemy : public AActor
{
    GENERATED_BODY()
public:
    APaperEnemy();
    virtual void Tick(float DeltaSeconds) override;
private:
    float Elapsed = 0;
};

UCLASS()
class PAPERPRACTICE_API APaperGameMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    APaperGameMode();
    virtual void InitGame(const FString& Map, const FString& Options, FString& Error) override;
};
