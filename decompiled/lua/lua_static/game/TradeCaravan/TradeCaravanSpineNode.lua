local ani_scale = 0.7
local TradeCaravanSpineNode = class("TradeCaravanSpineNode", function()
    return cc.Node:create()
end)

function TradeCaravanSpineNode:create(data)
	local view = TradeCaravanSpineNode.new()
    Drequire("game.TradeCaravan.TradeCaravanSpineNode_ui"):create(view)
    view:initView(data)
	return view
end

function TradeCaravanSpineNode:ctor()
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
end

function TradeCaravanSpineNode:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
end

function TradeCaravanSpineNode:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function TradeCaravanSpineNode:initView(data)
   self.m_data = data
   if data.isSelf then
        local spine = self.m_ctrl:createAnimation("sk_trade_AniCarGray.atlas", "sk_trad_carGray.json")
        if not spine then
            return
        end
        self.ui.m_nodeEmptySpine:setScale(ani_scale)
        self.ui.m_nodeEmptySpine:addChild(spine)
        spine:setAnimation(0, "ani1_big", true) 
   end
end

function TradeCaravanSpineNode:setFire(isShow)
    if self.m_spineFire then
        self.m_spineFire:setVisible(isShow)
        return
    end
    self.m_spineFire = self.m_ctrl:createAnimation("sk_trade_huo.atlas", "sk_trade_huo.json")
    if not self.m_spineFire then
        return
    end
    self.ui.m_nodeSpineFire:addChild(self.m_spineFire)
    if self.m_data.isSelf then
        self.m_spineFire:setAnimation(0, "ani1_big", true)
        self.ui.m_nodeSpineFire:setScale(ani_scale)
    else
        self.m_spineFire:setAnimation(0, "ani2_small", true)
    end
    self.m_spineFire:setVisible(isShow)
end

function TradeCaravanSpineNode:updateSpine(data, isRunning)
    self.ui.m_nodeSpine:removeAllChildren()
    local car_config = self.m_ctrl:getCaravanConfigById(data.configId)
    local spine = self.m_ctrl:createAnimation("sk_trade_AniCar" .. car_config.cart_resource_index .. ".atlas", "sk_trade_AniCar" .. car_config.cart_resource_index .. ".json")
    if not spine then
        return
    end
    self.ui.m_nodeSpine:addChild(spine)
    if self.m_data.isSelf then
        spine:setAnimation(0, "ani1_big", true)
        self.ui.m_nodeSpine:setScale(ani_scale)
    else
        spine:setAnimation(0, "ani2_small", true)
    end
    self:setFire(atoi(data.interceptedTimes) > 0)
end

function TradeCaravanSpineNode:onClickBtn()
    self.m_data.callback(self.m_data)
end

function TradeCaravanSpineNode:setCarData(data)
    self.m_carData = data
    self.m_endTime = nil

    if self.m_carData and self.m_ctrl:isRunningData(self.m_carData) then
        self.m_endTime = (atoi(self.m_carData.marchStartTime) + atoi(self.m_carData.marchNeedTime)) / 1000
    end

    if data and self.m_ctrl:isRunningData(self.m_carData) then
        self:updateSpine(data, self.m_endTime ~= nil)
    else
        self.ui.m_nodeSpine:removeAllChildren()
        self:setFire(false)
    end
end

function TradeCaravanSpineNode:updateSelf(dt)
    if not self.m_carData or not self.m_ctrl:isRunningData(self.m_carData) then
        self.ui.m_nodeEmpty:setVisible(true)
        self.ui.m_nodeLine:setVisible(false)
        self.ui.m_nodeReward:setVisible(false)
        return
    end

    self.ui.m_nodeEmpty:setVisible(false)
    self.ui.m_nodeReward:setVisible(false)

    if self.m_endTime then
        self.ui.m_nodeLine:setVisible(true)
        local nowTime = GlobalData:call("getTimeStamp")
        if self.m_endTime > nowTime then
            local lastTime = format_time(self.m_endTime - nowTime)
            self.ui.m_lb1:setString(lastTime)
        else
            self.ui.m_lb1:setString(getLang("53109908"))
            self.ui.m_nodeReward:setVisible(true)
        end
    else
        self.ui.m_nodeLine:setVisible(false)
    end
end

function TradeCaravanSpineNode:updateOther(dt)
    if not self.m_carData then
        self:setVisible(false)
        return
    end

    self:setVisible(true)
    self.ui.m_nodeLine:setVisible(false)
    self.ui.m_spAtk:setVisible(false)
    if self.m_carData.attackedMe then
        self.ui.m_spAtk:setVisible(self.m_carData.attackedMe == "1")
    end

    if self.m_endTime then
        local nowTime = GlobalData:call("getTimeStamp")
        if self.m_endTime > nowTime then
            local lastTime = format_time(self.m_endTime - nowTime)
            self.ui.m_nodeLine:setVisible(true)
            self.ui.m_lb1:setString(lastTime)
        else
            self.m_ctrl:removeTargetCarByUuid(self.m_carData.uuid)
            self.m_carData = nil
            CCSafeNotificationCenter:postNotification("TradeCaravanView_checkTargetRunning")
            return
        end
    end

    if self.m_carData.ownerServerId then
        if GlobalData:call("getPlayerInfo"):getProperty("selfServerId") ~= atoi(self.m_carData.ownerServerId) then
            self.ui.m_lb1:setString("#" .. self.m_carData.ownerServerId)
            self.ui.m_nodeLine:setVisible(true)
            self:setVisible(true)
        else
            self:setVisible(not self.m_ctrl:getOtherServerIsHide())
        end
    end
end

function TradeCaravanSpineNode:update(dt)
    if self.m_data.isSelf then
        self:updateSelf(dt)
    else
        self:updateOther(dt)
    end
end

return TradeCaravanSpineNode