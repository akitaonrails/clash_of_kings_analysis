local TradeCaravanTrainSetView = class("TradeCaravanTrainSetView", PopupBaseView)

function TradeCaravanTrainSetView:create(index) 
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face3")
    local view = TradeCaravanTrainSetView.new()
    Drequire("game.TradeCaravan.TradeCaravanTrainSetView_ui"):create(view, 0)
    if view:initView(index) == false then
        return nil
    end
    return view
end

function TradeCaravanTrainSetView:initView(index)
    self.m_hasSpineRes = false
    self.m_index = index
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
    self:setTroopExclude()
    self.ui.m_btnGo:setEnabled(false)
    local data = self.m_ctrl:getSelfCarData(self.m_index)
    if not data then
        self:addTroopNode("")
        self:addRewardNode()
        self.m_ctrl:newCaravan(index)
    else
        self:addTroopNode(data.uuid)
        self:addRewardNode()
        self:refreshCaravanUI(data, true)
    end

    self:setTitleName(getLang("53109935"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnGo, getLang("53109917"))
    self.m_convoyData = self.m_ctrl:getConvoyData()
    self.ui.m_lbGoCount:setString(getLang("53109905", self.m_ctrl:getMaxConvoyCount() - atoi(self.m_convoyData.escortTimes), self.m_ctrl:getMaxConvoyCount()))
    self.m_nextResetTime = atoi(self.m_convoyData.nextResetTime) / 1000
    return true
end

function TradeCaravanTrainSetView:setTroopExclude()
    local data = self.m_ctrl:getSelfCarData(3 - self.m_index)
    if not data then
        self.m_excludeData = {isAllSelect = true}
        return
    end
    self.m_excludeData = self.m_ctrl:getCaravanTroopData(data.uuid, self.m_ctrl:getActivityIndex())
end

function TradeCaravanTrainSetView:addTroopNode(uuid)
    if self.m_troopNode then
        return
    end
    local node = Drequire("game.TradeCaravan.TradeCaravanTroopNode"):create(uuid, self.m_excludeData)
    self.ui.m_nodeTroop:addChild(node)
    self.m_troopNode = node
    self:refreshSendButton()
end

function TradeCaravanTrainSetView:addRewardNode()
    local troopNodeSize = self.m_troopNode:getNodeSize()
    local size = self:getContentSize()
    local y = math.abs(self.ui.m_nodeReward:getPositionY())
    local y2 = self.ui.m_nodeTroop:getPositionY() + troopNodeSize.height/2
    local height = size.height - y - y2
    local rewardNode = Drequire("game.TradeCaravan.TradeCaravanTroopRewardNode"):create()
    self.ui.m_nodeReward:addChild(rewardNode)
    self.ui.m_nodeReward:setContentSize(cc.size(self.ui.m_nodeReward:getContentSize().width, height))
    local sizeData = {
        width = 96.6,
        height = 100,
        cellScale = 0.9
    }
    rewardNode:setNodeContentSize(cc.size(self.ui.m_nodeReward:getContentSize().width, height), true, sizeData)
    self.m_rewardNode = rewardNode
end

function TradeCaravanTrainSetView:setRefreshTip()
    if not self.m_tipNode then
        local tipNode = Drequire("game.CommonPopup.LongPressTipNode"):create({content="53109801", ccbi="TradeCaravanLongPressTipNode.ccbi", moduleType = 30, jumpCheckCD = true})
        if not tipNode then
            return
        end
        self.ui.m_nodeRefreshTip:addChild(tipNode)
        self.m_tipNode = tipNode
    end
    if self.m_tipNode then
        local str = self:getRefreshTipStr()
        if str then
            self.m_tipNode:setVisible(true)
            self.m_tipNode:setContent(str)
        else
            self.m_tipNode:setVisible(false)
        end
    end
end

function TradeCaravanTrainSetView:getRefreshTipStr()
    if not self.m_data then
        return ""
    end
    local array = string.split(self.m_ctrl:getSetConfigByName("convoy_cart_refresh_tip").k2, "|")
    local max = atoi(self.m_ctrl:getSetConfigByName("convoy_cart_refresh_tip").k1)
    local refreshTimes = atoi(self.m_data.refreshTimes)
    local count = max - refreshTimes
    local index = math.max(refreshTimes + 1, 1)
    if index > #array then
        return
    else
        return getLang(array[index], count)
    end
end

function TradeCaravanTrainSetView:setCostItem(index)
    local data = self.m_ctrl:getRefreshData(index)
    self.m_refreshData = data
    self:refreshCost(data)
end

function TradeCaravanTrainSetView:refreshCost(data)
    local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(data.id), "icon")..".png"
	local frame = CCLoadSprite:call('getSF', iconStr)
	if frame then
		self.ui.m_spCost:setSpriteFrame(frame)		
	end
    local sp_width = 45
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_spCost, sp_width, true)

    local total = 0
    local tinfo = ToolController:call("getToolInfoForLua", atoi(data.id))
    if tinfo then
        total = tonumber(tinfo:call("getCNT"))
    end

    self.ui.m_lbCost2:setString(data.count)
    self.ui.m_lbCost1:setString(total .. "/")
    local x = self.ui.m_lbCost2:getPositionX()
    local width = self.ui.m_lbCost2:getContentSize().width
    self.ui.m_lbCost1:setPositionX(x - width)
    local width2 = self.ui.m_lbCost1:getContentSize().width + 25
    self.ui.m_spCost:setPositionX(x - width - width2)
end

function TradeCaravanTrainSetView:onEnter()
    registerScriptObserver(self, self.newCaravanCmdCallback, "TradeCaravanView_newCaravanCmd_callback")
    registerScriptObserver(self, self.refreshCaravanCmdCallback, "TradeCaravanView_refreshCaravan_callback")
    registerScriptObserver(self, self.refreshTroopUI, "TradeCaravanView_marchForTradeCaravan_save")
    registerScriptObserver(self, self.recieveCallback, "TradeCaravanView_recieve_callback")
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function TradeCaravanTrainSetView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "TradeCaravanView_newCaravanCmd_callback")
    unregisterScriptObserver(self, "TradeCaravanView_refreshCaravan_callback")
    unregisterScriptObserver(self, "TradeCaravanView_marchForTradeCaravan_save")
    unregisterScriptObserver(self, "TradeCaravanView_recieve_callback")
end

function TradeCaravanTrainSetView:updateTime()
    if self.m_nextResetTime then
        local nowTime = GlobalData:call("getTimeStamp")
        local time = self.m_nextResetTime - nowTime
        if time >= 0 then
            self.ui.m_lbRefreshTime:setString(getLang("53109906", format_time(time)))
        else
            self.ui.m_lbRefreshTime:setString(getLang("53109906", "00:00:00"))
        end
    end
end

function TradeCaravanTrainSetView:newCaravanCmdCallback()
    local data = self.m_ctrl:getSelfCarData(self.m_index)
    self:refreshCaravanUI(data, true)
    self.m_troopNode:setUuid(data.uuid)
end

function TradeCaravanTrainSetView:refreshCaravanCmdCallback()
    local data = self.m_ctrl:getSelfCarData(self.m_index)
    self.m_newData = data
    if not self.m_hasSpineRes then
        self:refreshCaravanUI(data)
    else
        self:showRefreshAnimation(self.m_oldId, data.configId, data)
    end
end

local spineTag = 10000
function TradeCaravanTrainSetView:refreshCaravanUI(data, showSpine)
    if not data then
        local a = 1
    end
    self.m_data = data
    self.ui.m_lbTradeTime:setString(getLang("53109909", format_time_q(data.marchNeedTime / 1000)))
    local car_config = self.m_ctrl:getCaravanConfigById(data.configId)
    local config = self.m_ctrl:getCaravanTextureConfig()[tonumber(car_config.cart_resource_index)]
    self.ui.m_spIcon:setSpriteFrame(CCLoadSprite:call("getSF", config.icon))
    self.ui.m_spPeople:setSpriteFrame(CCLoadSprite:call("getSF", config.people))
    self.ui.m_spCarBg:setSpriteFrame(CCLoadSprite:call("getSF", config.bg3))
    self.ui.m_spCarBg2:setSpriteFrame(CCLoadSprite:call("getSF", config.bg3))
    self.ui.m_lbSparName:setString(getLang(config.spar_name))
    self.ui.m_lbCaravanName:setString(getLang(car_config.name))
    local color = self.m_ctrl:getColorByCarType(atoi(car_config.cart_resource_index))
    self.ui.m_lbSparName:setColor(color)
    self.ui.m_lbCaravanName:setColor(color)

    if showSpine then
        self.ui.m_nodeSpine:removeAllChildren()
        local spine = self:createSpineByIndex(atoi(car_config.cart_resource_index))
        if spine then
            self.m_hasSpineRes = true
            spine:setAnimation(0, "animation", true)
            spine:setTag(spineTag)
            self.ui.m_nodeSpine:addChild(spine)
        end
    end
    self.ui.m_spPeople:setVisible(self.m_hasSpineRes == false)

    self.m_rewardNode:clearRewardArray()
    self.m_rewardNode:setRewardData(data)

    self:setRefreshTip()
    self:setCostItem(atoi(self.m_data.refreshTimes + 1))

    self.m_oldId = data.configId
end

function TradeCaravanTrainSetView:refreshTroopUI()
    self.m_troopNode:refreshTroopChange(self.m_data.uuid)
    self:refreshSendButton()
end

function TradeCaravanTrainSetView:refreshSendButton()
    local num = self.m_troopNode:getSoldierNum()
    self.ui.m_btnGo:setEnabled(num > 0)
end

function TradeCaravanTrainSetView:onClickGo()
    if self.m_isReq then
        return
    end

    local function confirm()
        self.m_isReq = true
        self.m_ctrl:receive(self.m_data.uuid, self.m_ctrl:getActivityIndex())
    end

    if self:isReceiveTipColor(self.m_data) then
	    local _tips = getLang("53109944")
	    YesNoDialog:call("showYesNoFun",_tips, cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
        return
    end

    confirm()
end

function TradeCaravanTrainSetView:recieveCallback(dict)
    local data = dictToLuaTable(dict)
    if data.success == "1" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53109945"))
        PopupViewController:call("goBackPopupView")
    else
        self.m_isReq = false
    end
end

function TradeCaravanTrainSetView:onClickRefresh()
    if not self.m_refreshData then
        return
    end
    local info = ToolController:call("getToolInfoByIdForLua", self.m_refreshData.id)
    local total = tonumber(info:call("getCNT"))
    if total < atoi(self.m_refreshData.count) then
        self:showBuyDialog()
        return
    end

    local function confirm()
        self.m_ctrl:reqRefreshCaravan(self.m_data.uuid)
    end
    if self:isMaxColor(self.m_data) then
	    -- local _tips = getLang("53109941")
	    -- YesNoDialog:call("showYesNoFun",_tips, cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
        local key = "TradeCaravanTrainSetView_"
        local now = GlobalData:call("getTimeStamp")
        local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
        local markTime = CCUserDefault:sharedUserDefault():getIntegerForKey(key .. uid, 0)
        if now > markTime then
            local view = Drequire("game.TradeCaravan.TradeCaravanDrawView"):create(getLang("53109941"), key, confirm)
            PopupViewController:addPopupView(view)
        else
            confirm()
        end
        return
    end

	confirm()
end

function TradeCaravanTrainSetView:isMaxColor(data)
    return data.color == "4"
end

function TradeCaravanTrainSetView:isReceiveTipColor(data)
    return data.color == "1" or data.color == "2"
end

function TradeCaravanTrainSetView:showRefreshAnimation(configId, newId, data)
    local ratio = 1/30
    local time = (12 - 5) * ratio

    local car_config = self.m_ctrl:getCaravanConfigById(configId)
    local config = self.m_ctrl:getCaravanTextureConfig()[tonumber(car_config.cart_resource_index)]
    -- local spine = self:createSpineByIndex(atoi(car_config.cart_resource_index))
    local spine = self.ui.m_nodeSpine:getChildByTag(spineTag)
    -- spine:setAnimation(0, "animation", true)
    self.ui.m_spCarBg2:setSpriteFrame(CCLoadSprite:call("getSF", config.bg3))
    self.ui.m_spCarBg2:setVisible(true)
    self.ui.m_spCarBg2:setOpacity(255)
    spine:setOpacity(255)
    spine:runAction(cc.Sequence:create(
        cc.DelayTime:create(ratio * 5),
        cc.FadeTo:create(time, 0), 
        cc.CallFunc:create(function()
            spine:removeFromParent()
            self.ui.m_spCarBg2:setVisible(false)
    end)))
    self.ui.m_spCarBg2:runAction(cc.Sequence:create(
        cc.DelayTime:create(ratio * 5),
        cc.FadeTo:create(time, 0)
    ))

    car_config = self.m_ctrl:getCaravanConfigById(newId)
    config = self.m_ctrl:getCaravanTextureConfig()[tonumber(car_config.cart_resource_index)]
    self.ui.m_spCarBg:setSpriteFrame(CCLoadSprite:call("getSF", config.bg3))
    self.ui.m_spCarBg:setOpacity(0)
    local spine2 = self:createSpineByIndex(atoi(car_config.cart_resource_index))
    spine2:setAnimation(0, "animation", true)
    self.ui.m_nodeSpine:addChild(spine2)
    spine2:setTag(spineTag)
    spine2:setOpacity(0)
    spine2:runAction(cc.Sequence:create(
        cc.DelayTime:create(ratio * 5),
        cc.FadeTo:create(time, 255), 
        cc.CallFunc:create(function()
            self:refreshCaravanUI(data)
    end)))
    self.ui.m_spCarBg:runAction(cc.Sequence:create(
        cc.DelayTime:create(ratio * 5),
        cc.FadeTo:create(time, 255)
    ))

    if not self.m_refreshLight then
        self.m_refreshLight = self.m_ctrl:createAnimation("sk_trade_refreshLight.atlas", "sk_trade_refreshLight.json")
        if self.m_refreshLight then
            self.ui.m_nodeSpine3:addChild(self.m_refreshLight)
        end
    end
    self.m_refreshLight:setAnimation(0, "animation", false)
end

function TradeCaravanTrainSetView:createSpineByIndex(index)
    return self.m_ctrl:createAnimation("sk_trade_people" .. index .. ".atlas", "sk_trade_people" .. index .. ".json")
end

function TradeCaravanTrainSetView:showBuyDialog()
    local info = ToolController:call("getToolInfoByIdForLua", self.m_refreshData.id)
    local p = self.ui.m_spCost:convertToWorldSpace(ccp(-55, -55))
    local url = CCCommonUtilsForLua:call("getIcon", tostring(info:getProperty("itemId")))
    local title = info:call("getName")
    local des = getLang(info:getProperty("des"))
    local price = info:getProperty("price")
    local color = info:getProperty("color")
    local function onYes(pObj) self:onYes1(pObj) end
    local handler = self:registerHandler(onYes)	
    local dialog = StoreBuyConfirmDialog:call("showForLua2", url, title, des, price, color, handler, p, WorldResourceType.Gold)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local gold = playerInfo:getProperty("gold")
    local maxNum = math.floor(gold / price)
    maxNum = math.max(1, maxNum)
    dialog:call("showSliderBar", maxNum) 
    self.m_dialog = dialog
end

function TradeCaravanTrainSetView:onYes1(pObj)
	local num = 1
	if (pObj) then
		local cInt = tolua.cast(pObj, "CCInteger")
		if cInt then num = cInt:getValue() end
	end
	
    local info = ToolController:call("getToolInfoByIdForLua", self.m_refreshData.id)
    local price = info:getProperty("price")
	local function callback() self:onYes1Callback() end
	local callfunc = cc.CallFunc:create(callback)
	ToolController:call("buyTool", self.m_refreshData.id, num, callfunc, atoi(price), false, false, "TradeCaravanTrainSetView")
    if self.m_dialog then
        self.m_dialog:call("closeSelf")
    end
end

function TradeCaravanTrainSetView:onYes1Callback()
	self:refreshCost(self.m_refreshData)
    -- if self.m_dialog then
    --     self.m_dialog:call("closeSelf")
    -- end
end

return TradeCaravanTrainSetView