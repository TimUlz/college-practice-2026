#pragma once
#include "CoreMinimal.h"
#include "PaperAnimSet.generated.h"
class UPaperFlipbook;

USTRUCT(BlueprintType)
struct FPaperAnimSet
{
    GENERATED_BODY()
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Idle;
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Run;
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Jump;
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Fall;
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Attack;
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Hit;
    UPROPERTY(EditAnywhere,BlueprintReadWrite,Category="Orbit") TObjectPtr<UPaperFlipbook> Death;
};
