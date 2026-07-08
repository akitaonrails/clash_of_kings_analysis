-- 新怀旧首充57759
local FirstRechargeNode = class("FirstRechargeNode", cc.Node)

function FirstRechargeNode:create(id, viewSize, fromType)
    local view = FirstRechargeNode.new()
    Drequire("game.WelfareIntegrate.firstRecharge.FirstRechargeNode_ui"):create(view, 1, viewSize)
    if view:initView(id,fromType) then
        return view
    end
    return false
end

function FirstRechargeNode:initView(id, fromType)
    CCLoadSprite:call("loadDynamicResourceByName", "FirstRecharge_face")
    self.ctrl = require("game.WelfareIntegrate.firstRecharge.FirstRechargeCtl").getInstance()
    self.m_activityId = id
    
    self.ui.m_lblReward:setString(getLang("9700358"))
    self.ui.m_lblRewardNext:setString(getLang("177163"))
    self:getRewardBack()
    self:refreshView()

    local winSize = cc.Director:getInstance():getIFWinSize()
    if fromType == "1" then
        if winSize.height <= 1139 then
            self.ui.m_content:setPosition(self.ui.m_preNodeShort:getPosition())
        else
            self.ui.m_content:setPosition(self.ui.m_preNode:getPosition())
        end
    else
        if winSize.height <= 1139 then
            self.ui.m_content:setPosition(self.ui.m_preNodeShort:getPosition())
            self.ui.m_bannerSpr:setPositionY(self.ui.m_bannerShort:getPositionY())
            self.ui.m_bannerAni:setPositionY(self.ui.m_bannerShort:getPositionY())
            self.ui.m_lbDesc1:setPositionY(self.ui.m_lbDesc1Short:getPositionY())
            self.ui.m_lbDesc2:setPositionY(self.ui.m_lbDesc2Short:getPositionY())
        end
    end
    self:playAniByName(self.ui.m_bannerAni, "skinparticle/sk_firstrecharge_long", "sk_firstrecharge_long", "animation", true)

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	-- return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return true
end

function FirstRechargeNode:refreshRewardView(rwdData,rewardIdx,isGet)
    local rewardData = {}
    if rwdData then
        local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para3")
        local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para4")
        local temp = {para3,para4}
        local blindStr = temp[rewardIdx]
        blindStr = blindStr..","
        for k, v in pairs(rwdData) do
            local id = v.value.id
            local str = id..","
            local pos1, pos2 = string.find(blindStr, str)
            if pos1 then
                v.addBlingAni = true
            end
            rewardData[#rewardData + 1] = v
        end	
    end

    self.ui["m_layerReward"..rewardIdx]:removeAllChildren()
    local width = #rewardData * 125
    local rewardBgWidth = #rewardData * 130
    if width > 500 then
        rewardBgWidth,width = 500,500
    end

    local tn = utils.getMultiRewardNode(rewardData,{width,"icon_kuang.png",
    94,130,1,{cc.c3b(255, 255, 255),18},8})
    local rewardBg = self.ui["m_rewardBg"..rewardIdx]
    self.ui["m_layerReward"..rewardIdx]:addChild(tn)
    local height = rewardBg:getContentSize().height
    self.ui["m_layerReward"..rewardIdx]:setContentSize(cc.size(width,height))

    local childTable = tn:getChildren()
    for i = 1,#childTable do
        local childTableB = childTable[i]:getChildren()
        for k = 1,#childTableB do
            local addBlingAni = rewardData[k] and rewardData[k].addBlingAni or false
            if childTableB[k] then
                if addBlingAni==true then
                    self:playAniByName(childTableB[k], "skinparticle/sk_shine_kuang_jin", "sk_shine_kuang_jin", "animation", true, 101)
                end
                if isGet then
                    local bgWidth = 90
                    local bg = cc.LayerColor:create(cc.c4b(0, 0, 0, 100))
                    bg:setContentSize(cc.size(bgWidth,bgWidth))
                    bg:setPosition(ccp(-bgWidth/2,-bgWidth/2))
                    childTableB[k]:addChild(bg,1)
                    local yesSpr = CCLoadSprite:call("createSprite", "green_yes.png")
                    childTableB[k]:addChild(yesSpr,1)
                end
            end
        end
    end
end

function FirstRechargeNode:getRewardBack()
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para1")
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para2")
    local rewardIds = { para1,para2 }
    local list = {}
    for index = 1, #rewardIds do
        local rewardId = rewardIds[index]
        local rewards1 = GlobalData:call("getCachedRewardData", rewardId)
        if not rewards1 then
            table.insert(list,rewardId)
        else
            local rwdData = arrayToLuaTable(rewards1)
            local isGet = false
            if index == 1 and self.ctrl.m_state == "2" then
                isGet = true
            end
            if self.ctrl.m_state == "3" then
                isGet = true
            end
            self:refreshRewardView(rwdData,index,isGet)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

function FirstRechargeNode:updateTime()
    if not self.rewardEndTime then return end
	local now = LuaController:call("getWorldTime")
	if now < self.rewardEndTime then
		local leftTime = self.rewardEndTime - now
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, format_time(leftTime))
	else
        self.ui.m_btnConfirm:setVisible(false)
        self.ctrl:reqData()
        self.rewardEndTime = nil
	end
end

function FirstRechargeNode:refreshView(showRewardTip)
    local state = self.ctrl.m_state or -1
    local btnStr = ""
    local reward2Time = self.ctrl.m_reward2Time/1000 or 0
    local rewardEndTime = GlobalData:call("changeTime", reward2Time)
    self.rewardEndTime = nil
    if state == "0" then
        btnStr = getLang("53119810")--53119810=立即充值
    elseif state == "1" then
        btnStr = getLang("101313")--101313=领取
        local now = LuaController:call("getWorldTime")
        showRewardTip = showRewardTip and now < rewardEndTime
    elseif state == "2" then
        self.rewardEndTime = rewardEndTime
    elseif state == "3" then
        btnStr = getLang("101312")--101312=已领取
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, btnStr)
    self.ui.m_btnConfirm:setVisible(state ~= "-1")
    self.ui.m_btnConfirm:setEnabled(state ~= "3")
    if showRewardTip then
        self:onClickTipReward()
    end
    self:updateTime()
end

function FirstRechargeNode:onClickConfirm()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local state = self.ctrl.m_state
    if state == "0" then
        LiBaoController.getInstance():showLiBaoView("showExchangePopup")
    elseif state == "1" then
       self.ctrl:reqGetReward()
    end
end

function FirstRechargeNode:onClickTipReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local payTimes = self.ctrl.m_payTimes or ""
    self.ui.m_ruleLabel:setString(getLang("177164",payTimes))
	self.ui.m_desNode:setVisible(true)
	local function callback()
        self.ui.m_desNode:setVisible(false)
	end
	performWithDelay(self, callback, 3)
end

function FirstRechargeNode:playAniByName(pNode, jsonName, atlasName, aniName, loopState, tag)
    local atlasfile    = atlasName..".atlas"
    local jsonfile     = jsonName..".json"
    local animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if animationObj then
        if tag then
            pNode:addChild(animationObj,tag)
            animationObj:setPosition(cc.p(0,3))
        else
            pNode:addChild(animationObj)
        end
        animationObj:setAnimation(0, aniName, loopState)
    end
end

function FirstRechargeNode:onTouchBegan( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
		return true
	end
	return false
end

function FirstRechargeNode:onTouchEnded( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
        CCSafeNotificationCenter:call("postNotification", "msg.FirstRechargeNode.close")
	end
end

function FirstRechargeNode:getRewardRefresh()
	self:refreshView(true)
end

function FirstRechargeNode:onEnter()
    self.ctrl:reqData()
    cc.UserDefault:getInstance():setBoolForKey(self.ctrl:getFirstRedKey(), false)
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.refreshView, 'MSG_FIRSTRECHARGE_DATA')
    registerScriptObserver(self, self.getRewardRefresh, 'MSG_FIRSTRECHARGE_DATATIP')
    registerScriptObserver(self, self.getRewardBack, 'MSG_FIRSTRECHARGE_REWARDGETED')
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function FirstRechargeNode:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "MSG_FIRSTRECHARGE_DATA")
    unregisterScriptObserver(self, "MSG_FIRSTRECHARGE_DATATIP")
    unregisterScriptObserver(self, "MSG_FIRSTRECHARGE_REWARDGETED")
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

-- 清理活动
function FirstRechargeNode:clearIcon()
    CCSafeNotificationCenter:postNotification("FirstRechargeIcon:closeIcon")
end

return FirstRechargeNode