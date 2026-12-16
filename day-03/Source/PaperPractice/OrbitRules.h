#pragma once

// Я отделил расчёты от движка, чтобы проверять их обычным компилятором C++.
namespace Orbit
{
    constexpr float Width = 1920.f;
    constexpr float End = Width * 3;
    constexpr float Grace = 0.12f;
    constexpr float JumpSpeed = 850.f;
    constexpr float RunSpeed = 650.f;
    struct Point { float X, Z; };
    struct Block { float X, Top, Width; };
    constexpr Block Platforms[] = {{1320,180,520},{3180,220,560}};
    constexpr Point Coins[] = {{1320,246},{3180,286},{5170,66}};
    constexpr float Camera(float x)
    {
        return x < Width/2 ? Width/2 : (x > End-Width/2 ? End-Width/2 : x);
    }
    constexpr bool CanJump(bool grounded, float remaining, bool used)
    {
        return !used && (grounded || remaining > 0);
    }
    inline float Patrol(float elapsed)
    {
        const float phase = elapsed - static_cast<int>(elapsed/6.f)*6.f;
        return 4200.f + (phase < 3.f ? phase : 6.f-phase)*200.f;
    }
    struct Wallet
    {
        int Count = 0;
        bool Collect(bool& taken)
        {
            if (taken) return false;
            taken = true;
            ++Count;
            return true;
        }
    };
}
