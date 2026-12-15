using Godot;

public partial class Hud : CanvasLayer
{
    private Player player;
    private Session session;
    private Control overlay;
    private Label timer;

    public override void _Ready()
    {
        player = GetNode<Player>("../Player");
        session = GetNode<Session>("/root/Session");
        overlay = GetNode<Control>("Screen/Overlay");
        timer = GetNode<Label>("Screen/Top/Timer");
        GetNode<Button>("Screen/Top/Pause").Pressed += Toggle;
        GetNode<Button>("Screen/Overlay/Resume").Pressed += Toggle;
        if (session.ForceTouch)
            foreach (var child in GetNode("Screen").GetChildren())
                if (child is TouchScreenButton button)
                    button.VisibilityMode = TouchScreenButton.VisibilityModeEnum.Always;
        player.StatsChanged += Refresh;
        Refresh();
    }

    private void Refresh()
    {
        GetNode<TextureProgressBar>("Screen/Top/Vitals/Bar").Value = player.Health;
        GetNode<Label>("Screen/Top/Vitals/HP").Text = $"HP   {player.Health} / 100";
        GetNode<Label>("Screen/Top/Stats").Text =
            $"Щит  {player.Shield}      Монеты  {player.Coins}      Счёт  {player.Score}      Сила  {player.Power}";
    }

    public override void _Process(double delta) =>
        timer.Text = player.SecondsLeft > 0 ? $"×1.6   {player.SecondsLeft:0.0} с" : "";

    public override void _UnhandledInput(InputEvent e)
    {
        if (e.IsActionPressed("ui_cancel")) Toggle();
    }

    private void Toggle()
    {
        overlay.Visible = !overlay.Visible;
        session.SetState(overlay.Visible ? GameState.Paused : GameState.Playing);
    }
}
