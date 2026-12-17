#pragma once
#include "CoreMinimal.h"
#include "Commandlets/Commandlet.h"
#include "PreparePaperCommandlet.generated.h"

UCLASS()
class UPreparePaperCommandlet : public UCommandlet
{
    GENERATED_BODY()
public:
    UPreparePaperCommandlet();
    virtual int32 Main(const FString& Params) override;
};
