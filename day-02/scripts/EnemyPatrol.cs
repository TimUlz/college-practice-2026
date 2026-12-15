using Godot;

public partial class EnemyPatrol : EnemyStanding
{
    [Export] public float Speed { get; set; } = 125;
    private PathFollow2D follow;
    private float length, distance;
    public override void _Ready()
    {
        base._Ready();
        follow = GetParent<PathFollow2D>();
        length = follow.GetParent<Path2D>().Curve.GetBakedLength();
    }
    public override void _PhysicsProcess(double delta)
    {
        distance = (distance + Speed * (float)delta) % (2 * length);
        follow.Progress = Mathf.PingPong(distance, length);
    }
}
