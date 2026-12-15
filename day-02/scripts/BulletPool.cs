using Godot;
using System.Collections.Generic;

// Резерв для будущей стрельбы. На втором этапе атака героя ещё не используется.
public partial class BulletPool : Node2D
{
    private readonly Queue<Node2D> free = new();
    public override void _Ready()
    {
        for (int i = 0; i < 20; i++)
        {
            var bullet = new Polygon2D {
                Polygon = new Vector2[] { new(-4,-2), new(4,0), new(-4,2) },
                Color = new Color("56eed7")
            };
            AddChild(bullet);
            Return(bullet);
        }
    }

    public Node2D Rent()
    {
        if (!free.TryDequeue(out var bullet)) return null;
        bullet.ProcessMode = ProcessModeEnum.Inherit;
        bullet.Show();
        return bullet;
    }

    public void Return(Node2D bullet)
    {
        if (bullet.GetParent() != this || free.Contains(bullet)) return;
        bullet.Hide();
        bullet.ProcessMode = ProcessModeEnum.Disabled;
        free.Enqueue(bullet);
    }
}
