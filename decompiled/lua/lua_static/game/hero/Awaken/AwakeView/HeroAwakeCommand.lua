--[[
    HeroAwakeCommand
    英雄觉醒协议
        协议名：generalAwake.awake
        传入：
            generalId   int     英雄id
        返回：
            awakeLevel  int     英雄觉醒等级
]]

local HeroManager = require("game.hero.HeroManager")

local HeroAwakeCommand = class("HeroAwakeCommand", LuaCommandBase)

function HeroAwakeCommand.create(heroId)
    local ret = HeroAwakeCommand.new()
    ret:initWithName("generalAwake.awake")
    ret:putParam("generalId", CCInteger:create(atoi(heroId)))
    ret.m_heroId = heroId

    return ret
end

function HeroAwakeCommand:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    -- awakeLevel  int  英雄觉醒等级
    local awakeLevel = tonumber(params.awakeLevel)
    if awakeLevel then
        HeroManager.updateAwakeLevel(self.m_heroId, awakeLevel)
        CCSafeNotificationCenter:postNotification("HeroAwakeView:refreshView")

        if awakeLevel == HeroAwakeLevel.LV_0 then  -- 首次觉醒动画
            local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeShowView"):create(self.m_heroId, 2)
            PopupViewController:call("addPopupView", view)
        else  -- 后续觉醒只弹界面
            local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeSuccessView"):create(self.m_heroId)
            PopupViewController:call("addPopupView", view)
        end
    end

    return true
end

return HeroAwakeCommand