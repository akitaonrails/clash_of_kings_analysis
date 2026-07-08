---
--- Created by pengzhou.
--- DateTime: 2018/4/20 上午11:48
---


local ActivityArmamentGameIcon = class("ActivityArmamentGameIcon", function()
    return cc.Layer:create()
end)

function ActivityArmamentGameIcon:create(data)
    local ret = ActivityArmamentGameIcon.new()
    Drequire("game.activity.armament.ActivityArmamentGameIcon_ui"):create(ret,0)
    ret:setData(data)
    return ret
end

--{
--"type"  = "7"
--"value" = {
--        "id"  = "200353"
--        "num" = "1"
--    }
--}

function ActivityArmamentGameIcon:setData(data)

    if data.value.id and  self.ui.m_iconNode then
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(data.value.id), self.ui.m_iconNode, CCSizeMake(65, 65))
    end

    if data.value.num then
        self.ui.m_pNum:setString(data.value.num)
    end

end

return ActivityArmamentGameIcon