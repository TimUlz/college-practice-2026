using Godot;

public partial class Player : CharacterBody2D
{
    [Export] public float Speed { get; set; } = 300f;
    private AnimatedSprite2D sprite = null!;
    private Vector2 margin;

    public override void _Ready()
    {
        sprite = GetNode<AnimatedSprite2D>("AnimatedSprite2D");
        margin = sprite.SpriteFrames.GetFrameTexture("idle", 0).GetSize() / 2;
        sprite.Play("idle");
    }

    public override void _PhysicsProcess(double delta)
    {
        Vector2 input = Input.GetVector("move_left", "move_right", "move_up", "move_down");
        Velocity = input * Speed;
        MoveAndSlide();

        // Игровое поле совпадает с логическим размером окна.
        Position = Position.Clamp(margin, GetViewportRect().Size - margin);
        if (input.X != 0)
            sprite.FlipH = input.X < 0;
        sprite.Play(input.IsZeroApprox() ? "idle" : "run");
    }
}
