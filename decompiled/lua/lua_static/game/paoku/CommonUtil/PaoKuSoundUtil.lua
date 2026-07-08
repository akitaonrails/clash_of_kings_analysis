-- paoku 音效节流：同名音效短时间内重复触发只播一次。
--
-- 起因：BulletSystem 每个子弹命中、ShieldDead 每个敌人死亡、Soldier 每次开火都直接调
--   SoundController:call("playEffects", name)
-- 弹幕密集时一帧能触发 10+ 次同名音效。iOS 上 CocosDenshion 即使资源缓存了，每次
-- play 也会走 AudioSource 调度 + lua/C++ 跨边界开销，是已知卡顿源；同名重复音效叠在
-- 一起听感上也只是单次。
--
-- 默认 minInterval = 0.05s（≈ 同帧 + 临帧合并到 1 次），可按 name 单独覆盖。
-- 完全不影响"不同 effect 同帧触发"。
local PaoKuSoundUtil = {}

-- name → 最近一次实际播放的 os.clock 时间戳
local _lastPlayClock = {}

-- name → 自定义最小间隔（秒）；未设置走默认。
-- 例如某个长音效（爆炸 / 加兵成功）想严格只播一次，可以拉大。
local _intervalOverride = {}

local DEFAULT_MIN_INTERVAL = 0.05

function PaoKuSoundUtil.setInterval(name, seconds)
    _intervalOverride[name] = seconds
end

-- 节流播放：相邻两次同 name 间距 < minInterval 时直接丢弃。
-- name 为空 / SoundController 未注入时静默返回。
function PaoKuSoundUtil.play(name, minInterval)
    if not name or name == "" then
        return
    end
    if not SoundController then
        return
    end
    local interval = minInterval or _intervalOverride[name] or DEFAULT_MIN_INTERVAL
    if interval > 0 then
        local now = os.clock()
        local last = _lastPlayClock[name]
        if last and (now - last) < interval then
            return
        end
        _lastPlayClock[name] = now
    end
    SoundController:call("playEffects", name)
end

-- 手动重置（场景切换、reset 等可调用，避免 last 时间戳跨局污染）
function PaoKuSoundUtil.reset()
    _lastPlayClock = {}
end

return PaoKuSoundUtil
