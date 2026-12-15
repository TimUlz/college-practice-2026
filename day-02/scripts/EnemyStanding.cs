using Godot;

public partial class EnemyStanding : CharacterBody2D
{
    public override void _Ready() => GetNode<Area2D>("AttackZone").BodyEntered += OnBodyEntered;
    private void OnBodyEntered(Node2D body)
    {
        if (body.IsInGroup("player") && body is Player player)
            player.TakeDamage(10);
    }
}
