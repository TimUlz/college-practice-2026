using Godot;

public enum GameState { Menu, Playing, Paused, GameOver }

public partial class Session : Node
{
    public GameState State { get; private set; }
    public bool ForceTouch { get; set; }
    public int Score { get; private set; }
    public int Coins { get; private set; }

    public override void _Ready() => ProcessMode = ProcessModeEnum.Always;

    public void SetState(GameState next, Player player = null)
    {
        if (next == State) return;
        bool resume = State == GameState.Paused && next == GameState.Playing;
        State = next;
        GetTree().Paused = next == GameState.Paused;
        if (resume || next == GameState.Paused) return;
        if (next == GameState.GameOver)
        {
            Score = player.Score;
            Coins = player.Coins;
        }
        else Score = Coins = 0;
        string scene = next switch {
            GameState.Menu => "MainMenu",
            GameState.GameOver => "GameOver",
            _ => "Main"
        };
        GetTree().ChangeSceneToFile($"res://scenes/{scene}.tscn");
    }
}
