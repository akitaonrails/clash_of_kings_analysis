--@Description: 怀旧服登录下发的全局配置
--@Author: HanXiaoQiang
--@Date: 2020-03-04 17:15:46
--@LastEditTime: 2020-03-04 17:17:45
--@LastEditors: HanXiaoQiang

local GreenServerGlobalData = class("GreenServerGlobalData")
local _GreenServerGlobalData = nil

function GreenServerGlobalData:ctor()
    CC_SYNTHESIZE(self, "greenCallbackEndtime", "GreenCallbackEndtime", 0) --GreenServerIcon引导消失时间
    --TODO 需要的话继续补充,一定要在purge中清除
end

function GreenServerGlobalData.getInstance()
    if _GreenServerGlobalData == nil then
        _GreenServerGlobalData = GreenServerGlobalData.new() 
    end
    return _GreenServerGlobalData
end

--@description: 登录后下发配置
--@param : table
--@return: nil
function GreenServerGlobalData:initConfigData(data)
    --回归玩家主UI上引导Icon消失时间
    if GlobalDataCtr.isGoogleGreen() == false and data.greenCallbackEndtime then
        self:setGreenCallbackEndtime(math.floor(tonumber(data.greenCallbackEndtime)/1000))
        if self:getGreenCallbackEndtime() > getTimeStamp() then
            --玩家展示icon，提供怀旧服/正式服切换
            GlobalData:call("shared"):setProperty("m_canGoToGreenFlag",true)
            --创建图标
            local _icon_cfg = { iconName = "game.greenServer.gameUIIcons.GreenServerIcon", iconType = 2, order = 1.02, alone = 1 }
            UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"})
        end      
    end
end

function GreenServerGlobalData:purge()
    self:setGreenCallbackEndtime(0)
end

return GreenServerGlobalData