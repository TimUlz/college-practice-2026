using Godot;

public partial class Menu : Control
{
    public override void _Ready()
    {
        var session = GetNode<Session>("/root/Session");
        GetNode<Button>("Start").Pressed += () => session.SetState(GameState.Playing);
        if (Name == "GameOver")
        {
            GetNode<Label>("Result").Text = $"Счёт   {session.Score}      •      Монеты   {session.Coins}";
            GetNode<Button>("Back").Pressed += () => session.SetState(GameState.Menu);
        }
        else
        {
            GetNode<Button>("Exit").Pressed += () => GetTree().Quit();
            var settings = GetNode<Button>("Settings");
            void UpdateLabel() => settings.Text = session.ForceTouch ? "Стрелки: всегда" : "Стрелки: авто";
            UpdateLabel();
            settings.Pressed += () => { session.ForceTouch = !session.ForceTouch; UpdateLabel(); };
        }
        GetNode<Button>("Start").GrabFocus();
    }
}
