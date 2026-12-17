#include "PaperHUD.h"
#include "PaperHero.h"
#include "PaperGameMode.h"
#include "HealthComponent.h"
#include "Components/Button.h"
#include "Components/ProgressBar.h"
#include "Components/TextBlock.h"
#include "Kismet/GameplayStatics.h"

void UPaperHUD::NativeConstruct()
{
    Super::NativeConstruct();
    PauseButton->OnClicked.AddUniqueDynamic(this,&UPaperHUD::Clicked);
    ShowPause(false);
}

void UPaperHUD::Attach(APaperHero* Pilot)
{
    if (auto* Old=Bound.Get())
    {
        Old->Health->OnHealthChanged.RemoveDynamic(this,&UPaperHUD::HealthChanged);
        Old->OnScore.RemoveDynamic(this,&UPaperHUD::ScoreChanged);
    }
    Bound=Pilot;
    if (!Pilot) return;
    Pilot->Health->OnHealthChanged.AddUniqueDynamic(this,&UPaperHUD::HealthChanged);
    Pilot->OnScore.AddUniqueDynamic(this,&UPaperHUD::ScoreChanged);
    HealthChanged(Pilot->Health->CurrentHealth,Pilot->Health->MaxHealth);
    ScoreChanged(Pilot->GetCoins());
    ShowPause(false);
}

void UPaperHUD::NativeDestruct()
{
    Attach(nullptr);
    PauseButton->OnClicked.RemoveDynamic(this,&UPaperHUD::Clicked);
    Super::NativeDestruct();
}

void UPaperHUD::PulseDamage_Implementation(float Fraction)
{
    HealthBar->SetFillColorAndOpacity(Fraction<=0.3f ? FLinearColor(1,.08f,.18f) :
        (Fraction<=.6f ? FLinearColor(1,.55f,.08f) : FLinearColor(.07f,.93f,.69f)));
}

void UPaperHUD::HealthChanged(float Current,float Maximum)
{
    const float Ratio=Maximum>0 ? FMath::Clamp(Current/Maximum,0.f,1.f) : 0;
    HealthBar->SetPercent(Ratio);
    HealthText->SetText(FText::FromString(FString::Printf(TEXT("HP   %.0f / %.0f"),Current,Maximum)));
    PulseDamage(Ratio);
    if (Current<=0) ShowPause(false);
    UE_LOG(LogTemp,Display,TEXT("Orbit HUD HP %.0f"),Current);
}
void UPaperHUD::ScoreChanged(int32 Coins)
{
    ScoreText->SetText(FText::FromString(FString::Printf(TEXT("МОНЕТЫ    %02d / 03"),Coins)));
    if (Coins>=3) ShowPause(false);
    UE_LOG(LogTemp,Display,TEXT("Orbit HUD coins %d"),Coins);
}
void UPaperHUD::Clicked()
{
    if (auto* PC=Cast<APaperPlayerController>(GetOwningPlayer())) PC->TogglePause();
}
void UPaperHUD::ShowPause(bool Paused)
{
    PauseLabel->SetText(FText::FromString(Paused ? TEXT("ПРОДОЛЖИТЬ") : TEXT("ПАУЗА    P")));
    const bool Dead=Bound.IsValid() && Bound->Health->CurrentHealth<=0;
    const bool Done=Bound.IsValid() && Bound->GetCoins()>=3;
    Banner->SetText(FText::FromString(Paused ? TEXT("ПАУЗА") : (Dead ? TEXT("ПЕРЕЗАПУСК") :
        (Done ? TEXT("ОРБИТА ПРОЙДЕНА   /   R  —  ЗАНОВО") : TEXT("")))));
}
