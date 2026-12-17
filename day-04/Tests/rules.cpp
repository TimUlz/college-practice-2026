#include "../Source/PaperPractice/OrbitRules.h"
#include <cassert>
#include <cstdio>

int main()
{
    using namespace Orbit;
    static_assert(End == 5760 && Width == 1920);
    static_assert(sizeof(Platforms)/sizeof(Block) == 2);
    static_assert(sizeof(Coins)/sizeof(Point) == 3);
    static_assert(Grace == 0.12f);
    assert(CanJump(true,0,false));
    assert(CanJump(false,Grace-0.119f,false));
    assert(!CanJump(false,Grace-0.12f,false));
    assert(!CanJump(false,Grace,true));
    assert(Camera(280)==960 && Camera(2350)==2350 && Camera(5600)==4800);
    assert(Patrol(0)==4200 && Patrol(3)==4800 && Patrol(6)==4200);
    assert(Patrol(2)==Patrol(4));
    Wallet bag;
    bool picked[3]={};
    for (int i=0;i<3;i++)
    {
        assert(bag.Collect(picked[i]));
        assert(!bag.Collect(picked[i]));
        assert(Coins[i].X > i*Width && Coins[i].X < (i+1)*Width);
    }
    assert(bag.Count==3);
    for (const auto& platform : Platforms)
        assert(JumpSpeed*JumpSpeed/(2*980.f)>platform.Top);
    puts("PASS: jump window, camera, patrol, collectibles, platform heights");
}
