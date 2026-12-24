#include "Relay.h"
#include "Net/UnrealNetwork.h"
#include "Components/TextRenderComponent.h"
#include "Components/StaticMeshComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/PlayerState.h"
#include "GameFramework/GameStateBase.h"
#include "Camera/CameraComponent.h"
#include "Engine/Canvas.h"
#include "Engine/StaticMesh.h"
#include "Engine/DirectionalLight.h"
#include "Engine/TargetPoint.h"
#include "UObject/ConstructorHelpers.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "Modules/ModuleManager.h"
IMPLEMENT_PRIMARY_GAME_MODULE(FDefaultGameModuleImpl, Relay, "Relay");

ARelayMode::ARelayMode()
{
    DefaultPawnClass=ARelayPilot::StaticClass();
    HUDClass=ARelayHUD::StaticClass();
}
AActor* ARelayMode::ChoosePlayerStart_Implementation(AController* Player)
{
    if(NextSlot==0)
    {
        GetWorld()->SpawnActor<ADirectionalLight>(FVector(0,0,500), FRotator(-45,20,0));
        if(GameState) GameState->bAlwaysRelevant=true;
    }
    return GetWorld()->SpawnActor<ATargetPoint>(FVector(0, ((NextSlot++ % 6)-0.5f)*230,200),FRotator::ZeroRotator);
}
ARelayPilot::ARelayPilot()
{
    bReplicates=true;
    SetReplicateMovement(true);
    bAlwaysRelevant=false;
    SetNetCullDistanceSquared(2500.f*2500.f);
    PrimaryActorTick.bCanEverTick=true;
    auto* Move=GetCharacterMovement();
    Move->DefaultLandMovementMode=MOVE_Flying;
    Move->GravityScale=0;
    Move->MaxFlySpeed=300;
    Move->BrakingDecelerationFlying=1800;
    Orb=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Beacon"));
    Orb->SetupAttachment(GetRootComponent());
    Orb->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> MeshAsset(TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    Orb->SetStaticMesh(MeshAsset.Object);
    Label=CreateDefaultSubobject<UTextRenderComponent>(TEXT("Health"));
    Label->SetupAttachment(GetRootComponent());
    Label->SetRelativeLocation(FVector(0,0,85));
    Label->SetRelativeRotation(FRotator(0,180,0));
    Label->SetHorizontalAlignment(EHTA_Center);
    Label->SetWorldSize(32);
    auto* Camera=CreateDefaultSubobject<UCameraComponent>(TEXT("View"));
    Camera->SetupAttachment(GetRootComponent());
    Camera->SetRelativeLocation(FVector(-610,0,290));
    Camera->SetRelativeRotation(FRotator(-24,0,0));
}
void ARelayPilot::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
    Super::GetLifetimeReplicatedProps(OutLifetimeProps);
    DOREPLIFETIME(ARelayPilot, Health);
    DOREPLIFETIME(ARelayPilot, Kits);
}
void ARelayPilot::BeginPlay()
{
    Super::BeginPlay();
    bTest=FParse::Param(FCommandLine::Get(),TEXT("RelayTest"));
    OnRep_Health();
}
void ARelayPilot::OnRep_Health()
{
    Label->SetText(FText::FromString(FString::Printf(TEXT("%d HP"),Health)));
    Label->SetTextRenderColor(Health>=80 ? FColor::Cyan : FColor::Orange);
    UE_LOG(LogTemp,Display,TEXT("RELAY %s %s hp=%d"),HasAuthority()?TEXT("server"):TEXT("client"),*GetName(),Health);
}
void ARelayPilot::ServerUseItem_Implementation(FName Id)
{
    if(!HasAuthority()) return;
    const float Now=GetWorld()->GetTimeSeconds();
    const bool Ok=GetController() && Id==TEXT("MedKit") && Health>0 && Health<100 && Kits>0 && Now-LastUse>=1.f;
    if(Ok)
    {
        LastUse=Now;
        --Kits;
        Health=FMath::Min(Health+20,100);
        OnRep_Health();
        ForceNetUpdate();
        MulticastPulse();
    }
    UE_LOG(LogTemp,Display,TEXT("RELAY use %s accepted=%d hp=%d kits=%d"),*GetName(),int32(Ok),Health,Kits);
    ClientResult(Ok);
}
void ARelayPilot::ClientResult_Implementation(bool bOk)
{
    UE_LOG(LogTemp,Display,TEXT("RELAY receipt accepted=%d"),int32(bOk));
}
void ARelayPilot::MulticastPulse_Implementation(){ Pulse=0.35f; }
void ARelayPilot::Tick(float Dt)
{
    Super::Tick(Dt);
    Pulse=FMath::Max(0.f,Pulse-Dt);
    Orb->SetRelativeScale3D(FVector(1.f+Pulse));
    if(!IsLocallyControlled()) return;
    auto* PC=Cast<APlayerController>(GetController());
    if(!PC) return;
    AddMovementInput(FVector::ForwardVector,float(PC->IsInputKeyDown(EKeys::W))-float(PC->IsInputKeyDown(EKeys::S)));
    AddMovementInput(FVector::RightVector,float(PC->IsInputKeyDown(EKeys::D))-float(PC->IsInputKeyDown(EKeys::A)));
    if(PC->WasInputKeyJustPressed(EKeys::E)) ServerUseItem(TEXT("MedKit"));
    if(!bTest || !GetWorld()->GetGameState() || GetWorld()->GetGameState()->PlayerArray.Num()<2) return;
    Age+=Dt;
    if(Step==0 && Age>1) {ServerUseItem(TEXT("Invalid")); ServerUseItem(TEXT("MedKit")); ServerUseItem(TEXT("MedKit")); Step++;}
    if(Step==1 && Age>3) {ServerUseItem(TEXT("MedKit")); Step++;}
    if(Step==2 && Age>5)
    {
        for(TActorIterator<ARelayPilot> It(GetWorld()); It; ++It)
            UE_LOG(LogTemp,Display,TEXT("RELAY snapshot %s hp=%d kits=%d"),*It->GetName(),It->Health,It->Kits);
        Step++;
    }
}
void ARelayHUD::DrawHUD()
{
    Super::DrawHUD();
    const auto* P=Cast<ARelayPilot>(GetOwningPawn());
    if(!P || !Canvas) return;
    DrawRect(FLinearColor(0.01f,0.03f,0.08f,0.95f),24,24,450,98);
    DrawText(FString::Printf(TEXT("RELAY   /   HP %d     KITS %d"),P->Health,P->Kits),FLinearColor::White,44,40,nullptr,1.3f);
    DrawRect(FLinearColor(0.1f,0.9f,0.7f),44,69,P->Health*3.8f,6);
    DrawText(TEXT("WASD  Move       E  Use medical kit"),FLinearColor::White,44,88);
}
