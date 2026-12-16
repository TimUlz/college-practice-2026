#include "PaperHero.h"
#include "HealthComponent.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "Engine/LocalPlayer.h"
#include "Engine/Engine.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "InputMappingContext.h"
#include "InputAction.h"
#include "PaperFlipbookComponent.h"
#include "PaperFlipbook.h"
#include "TimerManager.h"

APaperHero::APaperHero()
{
    PrimaryActorTick.bCanEverTick = true;
    bUseControllerRotationYaw = false;
    GetCapsuleComponent()->InitCapsuleSize(32,48);
    auto* Movement = GetCharacterMovement();
    Movement->SetPlaneConstraintNormal(FVector::YAxisVector);
    Movement->SetPlaneConstraintEnabled(true);
    Movement->MaxWalkSpeed = Orbit::RunSpeed;
    Movement->JumpZVelocity = Orbit::JumpSpeed;
    Movement->AirControl = 0.95f;
    Health = CreateDefaultSubobject<UHealthComponent>(TEXT("Health"));
    Visual = CreateDefaultSubobject<UPaperFlipbookComponent>(TEXT("Visual"));
    Visual->SetupAttachment(RootComponent);
    Visual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Camera = CreateDefaultSubobject<UCameraComponent>(TEXT("Camera"));
    Camera->SetupAttachment(RootComponent);
    Camera->SetAbsolute(true,true,false);
    Camera->ProjectionMode = ECameraProjectionMode::Orthographic;
    Camera->OrthoWidth = Orbit::Width;
    Camera->AspectRatio = 16.f/9.f;
    Camera->bConstrainAspectRatio = true;
}

void APaperHero::BeginPlay()
{
    Super::BeginPlay();
    if (auto* PC = Cast<APlayerController>(GetController()))
        if (auto* Input = ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(PC->GetLocalPlayer()))
            if (Context) Input->AddMappingContext(Context,0);
    Visual->SetFlipbook(Idle);
}

void APaperHero::SetupPlayerInputComponent(UInputComponent* Input)
{
    Super::SetupPlayerInputComponent(Input);
    auto* Enhanced = CastChecked<UEnhancedInputComponent>(Input);
    if (MoveAction) Enhanced->BindAction(MoveAction,ETriggerEvent::Triggered,this,&APaperHero::Move);
    if (JumpAction) Enhanced->BindAction(JumpAction,ETriggerEvent::Started,this,&APaperHero::TryJump);
}

void APaperHero::Move(const FInputActionValue& Value)
{
    AddMovementInput(FVector::XAxisVector, Value.Get<FVector2D>().X);
}

void APaperHero::OnMovementModeChanged(EMovementMode Previous, uint8 Custom)
{
    Super::OnMovementModeChanged(Previous,Custom);
    if (GetCharacterMovement()->IsMovingOnGround())
    {
        bUsedJump = false;
        GetWorldTimerManager().ClearTimer(GraceTimer);
    }
    else if (Previous == MOVE_Walking && GetCharacterMovement()->IsFalling() && !bUsedJump)
        GetWorldTimerManager().SetTimer(GraceTimer,this,&APaperHero::EndGrace,Orbit::Grace,false);
}

void APaperHero::EndGrace() { bUsedJump = true; }

void APaperHero::TryJump()
{
    const bool Ground = GetCharacterMovement()->IsMovingOnGround();
    if (!Orbit::CanJump(Ground,GetWorldTimerManager().GetTimerRemaining(GraceTimer),bUsedJump)) return;
    bUsedJump = true;
    GetWorldTimerManager().ClearTimer(GraceTimer);
    if (Ground) Jump();
    else LaunchCharacter(FVector(0,0,Orbit::JumpSpeed),false,true);
}

void APaperHero::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    const auto X = GetVelocity().X;
    const bool Moving = FMath::Abs(X) > 1;
    auto* Frame = GetCharacterMovement()->IsFalling() ? Air.Get() : (Moving ? Run.Get() : Idle.Get());
    if (Visual->GetFlipbook() != Frame) Visual->SetFlipbook(Frame);
    if (Moving) Visual->SetRelativeScale3D(FVector(X < 0 ? -1 : 1,1,1));
    Camera->SetWorldLocationAndRotation(FVector(Orbit::Camera(GetActorLocation().X),1200,320),FRotator(0,-90,0));
}

void APaperHero::Collect(bool& Taken)
{
    if (Wallet.Collect(Taken) && GEngine)
        GEngine->AddOnScreenDebugMessage(3,3,FColor::Yellow,FString::Printf(TEXT("Coins: %d / 3"),Wallet.Count));
}
