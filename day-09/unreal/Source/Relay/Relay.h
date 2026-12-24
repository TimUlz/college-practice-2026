#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/HUD.h"
#include "Relay.generated.h"

UCLASS()
class ARelayPilot : public ACharacter
{
    GENERATED_BODY()
public:
    ARelayPilot();
    virtual void BeginPlay() override;
    virtual void Tick(float Dt) override;
    virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& Out) const override;
    UPROPERTY(ReplicatedUsing=OnRep_Health) int32 Health = 60;
    UPROPERTY(Replicated) int32 Kits = 2;
    UFUNCTION() void OnRep_Health();
    UFUNCTION(Server,Reliable) void ServerUseItem(FName Id);
    UFUNCTION(Client,Reliable) void ClientResult(bool bOk);
    UFUNCTION(NetMulticast,Unreliable) void MulticastPulse();
    UPROPERTY() TObjectPtr<class UTextRenderComponent> Label;
    UPROPERTY() TObjectPtr<UStaticMeshComponent> Orb;
    float LastUse = -2.f;
    float Pulse = 0.f;
    int32 Step = 0;
    float Age = 0.f;
    bool bTest = false;
};
UCLASS()
class ARelayMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    ARelayMode();
    virtual AActor* ChoosePlayerStart_Implementation(AController* Player) override;
    int32 NextSlot = 0;
};
UCLASS()
class ARelayHUD : public AHUD
{
    GENERATED_BODY()
public:
    virtual void DrawHUD() override;
};
