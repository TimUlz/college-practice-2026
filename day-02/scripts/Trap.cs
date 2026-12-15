using Godot;

public partial class Trap : Area2D
{
    [Export] public bool Acid { get; set; }
    public override void _Ready() => BodyEntered += OnBodyEntered;
    private void OnBodyEntered(Node2D body)
    {
        if (body.IsInGroup("player") && body is Player player)
        {
            player.TakeDamage(Acid ? 5 : 20);
            if (Acid) QueueFree();
        }
    }
}
