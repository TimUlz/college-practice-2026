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
#include "PaperGameMode.h"
#include "PaperEnemy.h"
#include "Engine/OverlapResult.h"
#include "Kismet/GameplayStatics.h"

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
    Visual->SetFlipbook(Anims.Idle);
    Health->OnDied.AddDynamic(this,&APaperHero::Die);
}

void APaperHero::SetupPlayerInputComponent(UInputComponent* Input)
{
    Super::SetupPlayerInputComponent(Input);
    for (auto Key : {EKeys::J,EKeys::LeftMouseButton,EKeys::Gamepad_FaceButton_Left})
        Input->BindKey(Key,IE_Pressed,this,&APaperHero::Attack);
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
    Cooldown-=DeltaSeconds;
    Invincible-=DeltaSeconds;
    const bool InAir=GetCharacterMovement()->IsFalling();
    auto* Frame = InAir ? (GetVelocity().Z>0 ? Anims.Jump.Get() : Anims.Fall.Get()) :
        (Moving ? Anims.Run.Get() : Anims.Idle.Get());
    if (Cooldown>.18f) Frame=Anims.Attack;
    if (Invincible>.86f) Frame=Anims.Hit;
    if (Health->CurrentHealth<=0) Frame=Anims.Death;
    Visual->SetSpriteColor(Invincible>0 && Health->CurrentHealth>0 ? FLinearColor(1,.45,.5) : FLinearColor::White);
    if (Visual->GetFlipbook() != Frame) Visual->SetFlipbook(Frame);
    if (Moving && Cooldown<=.18f) Facing=X<0 ? -1.f : 1.f;
    Visual->SetRelativeScale3D(FVector(Facing,1,1));
}

void APaperHero::CalcCamera(float DeltaTime,FMinimalViewInfo& Out)
{
    Camera->GetCameraView(DeltaTime,Out);
    Out.Location=FVector(Orbit::Camera(GetActorLocation().X),1200,320);
    Out.Rotation=FRotator(0,-90,0);
    Out.bAutoCalculateOrthoPlanes=false;
    Out.bUpdateOrthoPlanes=false;
    Out.OrthoNearClipPlane=1;
    Out.OrthoFarClipPlane=3000;
}

void APaperHero::Collect(bool& Taken)
{
    if (!Wallet.Collect(Taken)) return;
    OnScore.Broadcast(Wallet.Count);
    OnCrystal(Wallet.Count);
}
void APaperHero::Attack()
{
    if (Cooldown>0 || Health->CurrentHealth<=0 || UGameplayStatics::IsGamePaused(this)) return;
    Cooldown=.42f;
    GetWorldTimerManager().SetTimer(Swing,this,&APaperHero::Strike,.08f,false);
}
void APaperHero::Strike()
{
    TArray<FOverlapResult> Targets;
    GetWorld()->OverlapMultiByObjectType(Targets,GetActorLocation()+FVector(85*Facing,0,0),
        FQuat::Identity,FCollisionObjectQueryParams::AllDynamicObjects,FCollisionShape::MakeSphere(106));
    for (const auto& Result: Targets)
        if (auto* Bot=Cast<APaperEnemy>(Result.GetActor())) Bot->Hit();
}
bool APaperHero::Hurt()
{
    if (Invincible>0 || Health->CurrentHealth<=0 || Wallet.Count>=3) return false;
    Invincible=1.f;
    Health->ApplyDamage(25);
    return true;
}
void APaperHero::Die()
{
    GetWorldTimerManager().ClearTimer(Swing);
    GetCharacterMovement()->DisableMovement();
    if (auto* GM=GetWorld()->GetAuthGameMode<APaperGameMode>()) GM->HandleHeroDeath();
}
