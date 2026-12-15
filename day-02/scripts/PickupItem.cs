using Godot;

public partial class PickupItem : Area2D
{
    [Export] public string ItemType { get; set; } = "coin";
    private bool taken;
    public override void _Ready()
    {
        BodyEntered += OnBodyEntered;
        var sprite = GetNode<Sprite2D>("Sprite2D");
        var tween = CreateTween().SetLoops().SetTrans(Tween.TransitionType.Sine);
        tween.TweenProperty(sprite, "position:y", -5, 0.65);
        tween.TweenProperty(sprite, "position:y", 0, 0.65);
    }
    private void OnBodyEntered(Node2D body)
    {
        if (taken || !body.IsInGroup("player") || body is not Player player) return;
        taken = true;
        switch (ItemType)
        {
            case "coin": player.AddCoin(); break;
            case "health": player.Heal(); break;
            case "shield": player.AddShield(); break;
            case "speed": player.BoostSpeed(); break;
            case "power": player.AddPower(); break;
        }
        player.UpdateStats();
        var fade = CreateTween();
        fade.TweenProperty(this, "modulate:a", 0, 0.22);
        fade.TweenCallback(Callable.From(QueueFree));
    }
}
