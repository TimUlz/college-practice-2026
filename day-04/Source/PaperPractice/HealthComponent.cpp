#include "HealthComponent.h"

void UHealthComponent::BeginPlay()
{
    Super::BeginPlay();
    CurrentHealth = MaxHealth;
    OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);
}

void UHealthComponent::ApplyDamage(float Amount)
{
    if (Amount <= 0 || CurrentHealth <= 0) return;
    CurrentHealth = FMath::Max(0.f, CurrentHealth - Amount);
    OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);
    if (CurrentHealth == 0) OnDied.Broadcast();
}

void UHealthComponent::Heal(float Amount)
{
    if (Amount <= 0 || CurrentHealth <= 0) return;
    CurrentHealth = FMath::Min(MaxHealth, CurrentHealth + Amount);
    OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);
}
