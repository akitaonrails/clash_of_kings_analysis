-- @Author: yanwei
-- @Date: 2021-05-18 11:00:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-18 11:00:06
-- 属性提升界面
local HeroBadgeUpProsView = class('HeroBadgeUpProsView', PopupBaseView)


local isPlayAction = false 

function HeroBadgeUpProsView:create(proInfo)
    local view = HeroBadgeUpProsView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeUpProsView.ccbi",0,nil,true,
        {'onClickUp', 'onClickGetMore'})
    if view:initView(proInfo) then
        return view
    end
end

function HeroBadgeUpProsView:initView(proInfo)
    self.control = HeroBadgeController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.m_proInfo = proInfo
  --  registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang('671881')) -- 671881=信念净化
    self.ui.m_lblDesc:setString(getLang('671885')) -- 671885=信念提示
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUp, getLang('671882')) --671882=净化
    
    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
    
    self.m_operate = false
    self:updateView(false)
    self:initCResponseHandler()
    return true
end

function HeroBadgeUpProsView:updateView(showPowerAni)
    local proInfo = self.m_proInfo
    local config = proInfo.config
    
    local att_up_group 
    if config.att_up_group then
        att_up_group = self.configModel:getAttrUpEXPByGroupLv(config.att_up_group,proInfo.lv+1)
        if not att_up_group then
            --最大等级
            att_up_group = self.configModel:getAttrUpEXPByGroupLv(config.att_up_group,proInfo.lv)
        end
    end
    local name = getLang(config.effect_name)
    self.ui.m_lblName1:setString(name)
    -- now
    local value = self.control:getEffectStr(config.effect, proInfo.value, '%.3f')
    self.ui.m_lblValue1_2:setString(value)
    -- next
    local add = att_up_group and (tonumber(config.value_max)-tonumber(config.value_min))*tonumber(att_up_group.att_up)/1000 or tonumber(config.att_up_value)
    local nextValue = math.min(tonumber(config.value_max), proInfo.value + add)
    value = self.control:getEffectStr(config.effect, nextValue, '%.3f')
    self.ui.m_lblValue1:setString(value)
     
    if isPlayAction then 
		 CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_lblValue1,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_lblValue1))
		-- CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_lblValue1_2,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_lblValue1_2))
		 isPlayAction = false
	end 
    self:checkMaxValue()

    local att_up_cost = att_up_group and  att_up_group.cost or config.att_up_cost
    att_up_cost = string.split(att_up_cost, ';')
    if #att_up_cost<2 then
        return
    end
    self.m_itemId = att_up_cost[1]
    self.m_itemCost = tonumber(att_up_cost[2])
    self.ui.m_picNode:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.ui.m_picNode, cc.size(50, 50))
    self.ui.m_picNode:removeChildByTag(GOODS_BG_TAG)
    local sumNum = self:getItemNum()
    self.ui.m_itemNum:setString(CC_ITOA_2K(sumNum) .. '/'..CC_CMDITOA(self.m_itemCost))
    local color = cc.c3b(255,255,10)
    if self.m_itemCost>sumNum then
        color = cc.c3b(255, 0, 0)
    end
    self.ui.m_itemNum:setColor(color)

    if PowerCtrl:getInstance():isOpenBadgePower() then
        local oldPower = self.curPower
        local level = self.m_proInfo.lv
        if self.m_proInfo.lv == nil then --老护身符没有净化等级
            level = "0"
        end
        local cfg = self.m_proInfo.id..";"..tostring(level)
        self.curPower = HeroBadgeController:getSingleHeroBadgeRandomPower(cfg)
        if showPowerAni then
            local subPower = self.curPower - oldPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
        end
    end
end

function HeroBadgeUpProsView:checkMaxValue()
    -- 检查按钮
    local EPSILON = 0.0001 --根据精度需要 

    self.ui.m_btnUp:setEnabled(false)
    local info = self.m_proInfo
    local config = info.config
    local now = tonumber(info.value)
    local max = tonumber(config.value_max)
    if math.abs(max-now)<EPSILON then
        -- 最大值
        return true
    end
    self.ui.m_btnUp:setEnabled(true)
end

function HeroBadgeUpProsView:getItemNum(  )
	local itemId = atoi(self.m_itemId)
	local count = 0
    if itemId > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo == nil then
            return count
        end
        count = tinfo:call("getCNT")
    end
    return count
end

function HeroBadgeUpProsView:onTouchBegan(x, y)

    if  self.ui.m_btnUp:isEnabled() and  isTouchInside(self.ui.m_btnUp, x, y) then 
		self:onCResponseFunction("openCResponseHandler")
    else 
        
        if not isTouchInside(self.ui.m_touchNode, x, y) then
            self:call("closeSelf")
        end 
	-- elseif isTouchInside(self.ui.m_listNode, x, y) then
	-- 	self.touchType = 1
	end

    
    return true
end

function HeroBadgeUpProsView:onTouchMoved(x, y)

end

function HeroBadgeUpProsView:onTouchEnded(x, y)
    self:onCResponseFunction("closeCResponseHandler")
end

function HeroBadgeUpProsView:onClickUp()
    local sumNum = self:getItemNum()
    if self.m_itemCost>sumNum then
        self:onClickGetMore()
        return
    end

    self:onCResponseFunction("refreshClickNum")
	self.upgrading = true
    isPlayAction = true

    local cmd = self.control:getCmdManager()
    cmd:reqUpgradeAtt(self.m_proInfo.badgeUuid, self.m_proInfo.id)
end

function HeroBadgeUpProsView:onClickGetMore()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function HeroBadgeUpProsView:onUpgradeAtt(tbl)
    local att = tbl.att or ''
    att = string.split(att, '|')
    local pros = {}
    for k,v in ipairs(att) do
        local pro = string.split(v, ';')
        if #pro>1 then
            pros[pro[1]] = pro[2]
        end
    end
    local randomId = self.m_proInfo.config.id
    if pros[randomId] then
        self.m_proInfo.value = tonumber(pros[randomId])
    end
    local effectLv = tbl.info.attUpLevel --格式: 属性id;等级|属性id;等级
    local effectLvArr = {}
	if not string.isNilOrEmpty(effectLv) then
		 local tempArr = string.split(effectLv, '|')
		 for i,v in ipairs(tempArr) do
			local temp = string.split(v, ';')
			effectLvArr[temp[1]] = tonumber(temp[2])
		 end
	end
    if effectLvArr[randomId] then
        self.m_proInfo.lv = tonumber(effectLvArr[randomId])
    end
    self:updateView(true)

    self.m_operate = true
    self.upgrading = false 
end

function HeroBadgeUpProsView:refreshToolNum(ref)
	local id = ref and ref:getCString()
	if id then
        local sumNum = self:getItemNum()
        self.ui.m_itemNum:setString(CC_ITOA_2K(sumNum) .. '/'..CC_CMDITOA(self.m_itemCost))
        local color = cc.c3b(255,255,10)
        if self.m_itemCost>sumNum then
            color = cc.c3b(255, 0, 0)
        end
        self.ui.m_itemNum:setColor(color)
	end
end

function HeroBadgeUpProsView:onEnter()
    -- body
    gNotifierCenter:listen(Events.HeroBadgeOnUpgradeAtt, self.onUpgradeAtt, self)
    registerScriptObserver(self, self.refreshToolNum, PAYMENT_COMMAND_RETURN)
     self:onCResponseFunction("onEnter")
    --registerScriptObserver(self, self.updateView, MSG_REFREASH_TOOL_DATA)
end

function HeroBadgeUpProsView:onExit()
    -- body
    gNotifierCenter:ignoreScope(self)
    if self.m_operate then
        gNotifierCenter:trigger(Events.HeroBadgeUpgradeAtt)
    end
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    self:onCResponseFunction("onExit")
    --unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end

function HeroBadgeUpProsView:initCResponseHandler()
     
	if not  CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") then 
		return
	end 
	local params = {}
	params.continuou_data = {}
	params.longPress_data = {}
	params.moduleType = 6
	local callBack = function()
        
		if self.upgrading then 
			return 
		end 

        if not tolua.isnull(self) then 
             
            local sumNum = self:getItemNum()
            if self.m_itemCost <= sumNum then
            -- 判断道具
             local cmd = self.control:getCmdManager()
                cmd:reqUpgradeAtt(self.m_proInfo.badgeUuid, self.m_proInfo.id)
                self.mCResponse:refreshRequestNum()
                self.upgrading = true
                isPlayAction = true
            else 
                self.mCResponse.m_touchIdx = 0
            end
       

        end 
        
		-- if not tolua.isnull(self) then
		-- 	local state = self:getUIState()
		-- 	local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
		-- 	local baseConfig = baseConfigs[self.curBallIdx]
		-- 	local ballIndex = tonumber(baseConfig.index)
		-- 	if state == UI_STATE.UP_BASE then
		-- 		self.upgrading = true
		-- 		BattleBookCtl:reqUP(self.bookUuid,ballIndex)
		-- 	else 
		-- 		self.mCResponse.m_touchIdx = 0
		-- 	end 
		-- end
	end 


	params.longPress_data.requestCallback = callBack
	params.clickBtn = self.ui.m_btnUp
	params.obj = self
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(params)
    
end 

function HeroBadgeUpProsView:onCResponseFunction(name)

	if  self.mCResponse  then
		if self.mCResponse[name] then 
			self.mCResponse[name](self.mCResponse)
		end 
	end 
end 
return HeroBadgeUpProsView