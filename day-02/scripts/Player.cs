using Godot;

public partial class Player : CharacterBody2D
{
    [Signal] public delegate void StatsChangedEventHandler();
    [Export] public float Speed { get; set; } = 300;
    public int Health { get; private set; } = 100;
    public int Shield { get; private set; }
    public int Coins { get; private set; }
    public int Score { get; private set; }
    public int Power { get; private set; } = 1;
    public double SecondsLeft => boost.TimeLeft;
    private bool _invulnerable;
    private AnimatedSprite2D sprite;
    private Timer boost, immunity;

    public override void _Ready()
    {
        sprite = GetNode<AnimatedSprite2D>("AnimatedSprite2D");
        boost = new Timer { OneShot = true, Name = "Boost" };
        immunity = new Timer { OneShot = true, Name = "Immunity" };
        AddChild(boost);
        AddChild(immunity);
        immunity.Timeout += () => {
            _invulnerable = false;
            sprite.Modulate = Colors.White;
        };
    }

    public override void _PhysicsProcess(double delta)
    {
        var direction = Input.GetVector("move_left","move_right","move_up","move_down");
        if (direction.IsZeroApprox())
            direction = Input.GetVector("ui_left","ui_right","ui_up","ui_down");
        Velocity = direction * Speed * (SecondsLeft > 0 ? 1.6f : 1f);
        MoveAndSlide();
        Position = Position.Clamp(new Vector2(40,40), new Vector2(1080,728));
        if (direction.X != 0) sprite.FlipH = direction.X < 0;
        sprite.Play(direction.IsZeroApprox() ? "idle" : "run");
        for (int i = 0; i < GetSlideCollisionCount(); i++)
            if (GetSlideCollision(i).GetCollider() is RigidBody2D crate)
                crate.ApplyCentralImpulse(direction * 12);
    }

    public void TakeDamage(int damage)
    {
        if (_invulnerable || Health == 0) return;
        int blocked = Mathf.Min(Shield, damage);
        Shield -= blocked;
        Health = Mathf.Max(0, Health - damage + blocked);
        _invulnerable = true;
        sprite.Modulate = new Color("ff8484");
        immunity.Start(0.85);
        EmitSignal(SignalName.StatsChanged);
        if (Health == 0) CallDeferred(nameof(Die));
    }

    public void Die() => GetNode<Session>("/root/Session").SetState(GameState.GameOver, this);
    public void AddCoin() { Coins++; Score += 10; }
    public void Heal() => Health = Mathf.Min(100, Health + 20);
    public void AddShield() => Shield += 10;
    public void BoostSpeed() => boost.Start(5);
    public void AddPower() => Power += 3;
    public void UpdateStats() => EmitSignal(SignalName.StatsChanged);
}
