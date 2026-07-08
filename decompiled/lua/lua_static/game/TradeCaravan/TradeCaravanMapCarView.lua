local TradeCaravanMapCarView = class("TradeCaravanMapCarView", PopupBaseView)

function TradeCaravanMapCarView:create(data, isSelf) 
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face3")
    local view = TradeCaravanMapCarView.new()
    Drequire("game.TradeCaravan.TradeCaravanMapCarView_ui"):create(view, 1)
    if view:initView(data, isSelf) == false then
        return nil
    end
    return view
end

function TradeCaravanMapCarView:initView(data, isSelf)
    self.m_data = data
    self.m_isSelf = isSelf
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()

    self.ui.m_btnAttack:setEnabled(false)
    self.ui.m_btnDetail:setEnabled(false)
    if isSelf then
        self.ui.m_btnAttack:setVisible(false)
        self.ui.m_btnDetail:setPositionX(0)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDetail, getLang("53109911"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAttack, getLang("53109914"))

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self:refreshUI(data)
    self:addTroopNode(data)
    self:refreshPlayerNode(data)

    local convoyData = self.m_ctrl:getConvoyData()
    self.ui.m_lbHint:setString(getLang("53109907", self.m_ctrl:getMaxRobCount() - atoi(convoyData.robTimes), self.m_ctrl:getMaxRobCount()))
    self:initIntercepted(data)

    return true
end

function TradeCaravanMapCarView:initIntercepted(data)
    self.m_ctrl:setInterceptedSprite(data.interceptedTimes, self.ui.m_nodeRob, 35)
end

function TradeCaravanMapCarView:onEnter()
    registerScriptObserver(self, self.getCaravanDetailCallback, "TradeCaravanView_getCaravanDetailCmd_callback")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
    
    local array = {}
    table.insert(array, self.m_data.uuid)
    self.m_ctrl:reqGetCaravanDetail(array)
end

function TradeCaravanMapCarView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, "TradeCaravanView_getCaravanDetailCmd_callback")
end

function TradeCaravanMapCarView:getCaravanDetailCallback()
    self:initIntercepted(self.m_data)
    if self.m_data.invalid then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
    else
        self.ui.m_btnAttack:setEnabled(true)
        self.ui.m_btnDetail:setEnabled(true)
        self.m_troopNode:refreshRewardData(self.m_data) 
    end
end

function TradeCaravanMapCarView:update(dt)
    if not self.m_data then
        return
    end

    if self.m_endTime then
        local nowTime = GlobalData:call("getTimeStamp")
        if self.m_endTime > nowTime then
            local lastTime = format_time(self.m_endTime - nowTime)
            self.ui.m_lbTradeTime:setString(getLang("53109909", lastTime))
        else
            self.ui.m_lbTradeTime:setString("已到达")
        end
    end
end

function TradeCaravanMapCarView:refreshUI(data)
    self.m_endTime = (atoi(data.marchStartTime) + atoi(data.marchNeedTime)) / 1000
    local car_config = self.m_ctrl:getCaravanConfigById(data.configId)
    local config = self.m_ctrl:getCaravanTextureConfig()[tonumber(car_config.cart_resource_index)]
    self.ui.m_spIcon:setSpriteFrame(CCLoadSprite:call("getSF", config.icon))
    self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("getSF", config.bg4))
    self.ui.m_lbSparName:setString(getLang(config.spar_name))

    -- 剩余时间
    self.v_endTime = (atoi(data.marchStartTime) + atoi(data.marchNeedTime)) / 1000
end

function TradeCaravanMapCarView:refreshPlayerNode(data)
    local info = {}
    info.uid = data.ownerId
    info.name = data.ownerName
    info.sid = data.ownerServerId
    info.abbr = data.abbr
    info.pic = data.pic
    info.picfraId = data.picfraId
    info.picVer = data.picVer
    self.m_ctrl:setPlayerIcon(info, self.ui.m_text1, self.ui.m_headNode)
end

function TradeCaravanMapCarView:addTroopNode(data)
    if self.m_troopNode then
        return
    end
    local node = Drequire("game.TradeCaravan.TradeCaravanTroopNode4"):create(data)
    self.ui.m_nodeTroop:addChild(node)
    self.m_troopNode = node
end

function TradeCaravanMapCarView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function TradeCaravanMapCarView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function TradeCaravanMapCarView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function TradeCaravanMapCarView:updateView()
    if not self.updateStamp then
        return
    end
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function TradeCaravanMapCarView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        -- self.ui.m_lbTradeTime:setString(getLang("53109909", format_time(_time)))
        self.ui.m_lbTradeTime:setString(format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function TradeCaravanMapCarView:onClickAtk()
    -- self.m_ctrl:attackCaravan(self.m_data.uuid)

    self.m_ctrl:addEscortQueue(self.m_data)
    self.m_ctrl:gotoCaravan(self.m_data.uuid)
    self:call("closeSelf")
end

function TradeCaravanMapCarView:onClickDetail()
    self:call("closeSelf")
    local view = Drequire("game.TradeCaravan.TradeCaravanDetailCarView"):create(self.m_data, false)
    PopupViewController:addPopupInView(view)
end

return TradeCaravanMapCarView