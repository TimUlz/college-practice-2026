#pragma once
#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "PaperHUD.generated.h"

UCLASS()
class PAPERPRACTICE_API UPaperHUD : public UUserWidget
{
    GENERATED_BODY()
public:
    void Attach(class APaperHero* Pilot);
    void ShowPause(bool Paused);
    UFUNCTION(BlueprintNativeEvent, Category="Orbit")
    void PulseDamage(float Fraction);
protected:
    UPROPERTY(meta=(BindWidget)) TObjectPtr<class UProgressBar> HealthBar;
    UPROPERTY(meta=(BindWidget)) TObjectPtr<class UTextBlock> HealthText;
    UPROPERTY(meta=(BindWidget)) TObjectPtr<class UTextBlock> ScoreText;
    UPROPERTY(meta=(BindWidget)) TObjectPtr<class UButton> PauseButton;
    UPROPERTY(meta=(BindWidget)) TObjectPtr<class UTextBlock> PauseLabel;
    UPROPERTY(meta=(BindWidget)) TObjectPtr<class UTextBlock> Banner;
    virtual void NativeConstruct() override;
    virtual void NativeDestruct() override;
private:
    TWeakObjectPtr<class APaperHero> Bound;
    UFUNCTION() void HealthChanged(float Current, float Maximum);
    UFUNCTION() void ScoreChanged(int32 Coins);
    UFUNCTION() void Clicked();
};
