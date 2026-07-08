-- @Author: yanwei
-- @Date: 2021-07-21 16:44:31
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-21 16:44:31
-- 宠物技能升级
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetSkillUp = class('NCPetSkillUp', PopupBaseView)
function NCPetSkillUp:create(petSkillObj, petObj)
	local view = NCPetSkillUp.new()
	Drequire("game.NightCity.nightPet.view.NCPetSkillUp_ui"):create(view, 0)
	if view:initView(petSkillObj, petObj) then
		return view
	end
end

function NCPetSkillUp:initView(petSkillObj, petObj)
	-- registerTouchHandler(self.ui.m_touchNode)
	self:addTouchHandler()
	self.control = NCPetController:getInstance()
	self.configModel = self.control:getConfigModel()
	self.petModel = self.control:getPetModel()
	self.noticeCenter = self.control:getNoticeCenter()
	self.m_petSkillObj = petSkillObj
	self.m_petObj = petObj
	self.m_itemId1 = petObj.baseConfig.item
	self.m_itemId2 = self.configModel:getDataConfigByKey('k2')
	--title
	--164822=技能升级
	self.ui.m_titleLabel:setString(getLang('164822'))
	self.ui.m_lblDescTitle:setString(getLang('350274')) --350274=提升
	self.ui.m_lblDescTitle1:setString(getLang('350275')) --350275=当前：
	self.ui.m_lblDescTitle2:setString(getLang('350276')) --350276=提升后：
	if GlobalDataCtr.checkIsGreenServer() then
        self.ui.m_btnUpNode2:setVisible(false)
		self.ui.m_btnUpNode3:setVisible(true)
    end
	self:updateView(false)
	self:initCResponseHandler()
	
	self.m_touchUpIdx = 0 -- 长按的升级按钮下标
    return true
end

function NCPetSkillUp:addTouchHandler(node)
	local function onTouch(eventType, x, y)  
        if eventType == "began" then
            if self.onTouchBegan then
                return self.onTouchBegan(self, x, y)
            else
                return false
            end
        elseif eventType == "moved" then
            if self.onTouchMoved then
                return self.onTouchMoved(self, x, y)
            else
                return false
            end
        else
            if self.onTouchEnded then
                return self.onTouchEnded(self, x, y)
            else
                return false
            end
        end
    end

	self.ui.m_lblUpDesc:setVisible(not GlobalDataCtr.checkIsGreenServer())
	self.ui.m_lblUpDesc:setString(getLang('52237449')) --52237449=长按进行快速升级
    self.ui.m_touchNode:registerScriptTouchHandler(onTouch)
    self.ui.m_touchNode:setTouchEnabled(true)
end

function NCPetSkillUp:updateView(showPowerAni)
	--info
	local petSkillObj = self.m_petSkillObj
	local groupId = petSkillObj.groupId
	local level = tonumber(petSkillObj.level)
	local groupConfig = self.configModel:getNightPetSkillGroupById(groupId)
	local baseConfig = self.configModel:getNightPetSkillBaseByGroupLv(groupId, level)
	NCPetBaseInfo:setPetSkillInfo({
        name = self.ui.m_lblName,
        icon_skill = self.ui.m_sprIcon,
		desc = {lbl = self.ui.m_lblDesc, rich = true},
		exp = {lbl = self.ui.m_lblExpNum, progress = self.ui.m_progress, width = 260}
    }, petSkillObj)
	local nextLevel = level+1
	local nextBaseConfig = self.configModel:getNightPetSkillBaseByGroupLv(groupId, nextLevel)
	if not nextBaseConfig then
		-- max level
		nextLevel = level
		nextBaseConfig = self.configModel:getNightPetSkillBaseByGroupLv(groupId, nextLevel)
	end
	self.ui.m_lblLvNow:setString('Lv.'..level)
	self.ui.m_lblLvNext:setString('Lv.'..nextLevel)
	NCPetBaseInfo:setPetSkillDesc({lbl = self.ui.m_lblDescNext, rich = true}, nextBaseConfig)

	-- 按钮状态
	local petLevel = tonumber(self.m_petObj.level)
	local needLevel = tonumber(baseConfig.pet_level_limit) or petLevel
	local upInfo = self.petModel:getPetSkillUpgradeInfo(self.m_petSkillObj)
	local can = upInfo.can and petLevel>=needLevel
	-- 52237001=需要魔宠到达{0}级 --101752=已达到最大等级
	if upInfo.max then
		self.ui.m_lblTip:setVisible(true)
		self.ui.m_lblTip:setString(getLang('101752'))
	else
		self.ui.m_lblTip:setVisible(needLevel>petLevel)
		self.ui.m_lblTip:setString(getLang('52237001', needLevel))
	end
	local items = {self.m_itemId1, self.m_itemId2}
	for i, v in ipairs(items) do
		local itemId = tonumber(v)
		local tInfo = ToolController:call("getToolInfoForLua", itemId)
		if tInfo then
			local cnt = tInfo:call("getCNT")
			self.ui['m_btnUp'..i]:setEnabled(can and cnt>0)
			self.ui['m_lblItem'..i]:setString('+'..tInfo:getProperty('para1')..'exp')
			-- 52237014=拥有数量：{0}
			self.ui['m_lblItemNum'..i]:setString(getLang('52237014', cnt))
			-- icon
			if #self.ui['m_nodeItem'..i]:getChildren()<=0 then
				CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui['m_nodeItem'..i], cc.size(50, 50))
    			self.ui['m_nodeItem'..i]:removeChildByTag(GOODS_BG_TAG)
			end
		end
	end

	if GlobalDataCtr.checkIsGreenServer() then
		local itemId = tonumber(self.m_itemId1)
		local tInfo = ToolController:call("getToolInfoForLua", itemId)
		if tInfo then
			local cnt = tInfo:call("getCNT")
			local exp = atoi(tInfo:getProperty('para1'))
			local count = NCPetBaseInfo:getPetSkillUpNeedExpCount(self.m_petSkillObj, exp)
			self.ui.m_btnUp3:setEnabled(can and cnt>=count)
			self.canUp3 = can and cnt>=count
			self.ui.m_lblItemNum3:setString(getLang('52237014', cnt))
		end
	end

	--显示战力动画
    if PowerCtrl:getInstance():isOpenNightPetPower() then
        local curPower = self.control:getSingleNightPetPower(self.m_petObj)
        if showPowerAni then
            local subPower = curPower - self.curPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
        end
        self.curPower = curPower
    end
end

function NCPetSkillUp:initCResponseHandler()
	local params = {key = "night_pet", clickBtn=self.ui.m_btnUp1, moduleType=18}
    self.m_cresponseNode1 = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode1)
end

function NCPetSkillUp:onTouchBegan(x, y)
	if self.ui.m_btnUpNode1:isVisible() and touchInside(self.ui.m_btnUp1, x, y) then
		self.m_touchUpIdx = 1
	elseif self.ui.m_btnUpNode2:isVisible() and touchInside(self.ui.m_btnUp2, x, y) then
		self.m_touchUpIdx = 2
	else
		return false
	end
	self.ui['m_btnUp'..self.m_touchUpIdx]:setScale(1.1)
	self:scheduleUp()
	return true
end

function NCPetSkillUp:onTouchMoved(x, y)
	
end

function NCPetSkillUp:onTouchEnded(x, y)
	if self.m_touchUpIdx>0 then
		self.ui['m_btnUp'..self.m_touchUpIdx]:setScale(1)
	end
	if self.m_touchUpIdx>0 and (touchInside(self.ui.m_btnUp1, x, y) or touchInside(self.ui.m_btnUp2, x, y) ) then
		self:useUpTools()
	end
	self:unscheduleUp()
	self.m_touchUpIdx = 0
end

function NCPetSkillUp:scheduleUp()
	self:unscheduleUp()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:useUpTools(dt) end, 0.1, false)
end

function NCPetSkillUp:unscheduleUp()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function NCPetSkillUp:useUpTools()
	-- 连续使用道具
	local canUse = true
	if self.m_touchUpIdx == 0 then
		canUse = false
	end
	if not self.ui['m_btnUp'..self.m_touchUpIdx]:isEnabled() then
		canUse = false
	end
	if not canUse then
		self:unscheduleUp()
		return
	end
	if self.m_touchUpIdx == 1 then
		self:onClickUp1()
	elseif self.m_touchUpIdx == 2 then
		self:onClickUp2()
	end
end

function NCPetSkillUp:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetSkillUp:onClickUp1()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 道具1升级
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqSkillUpgrade(self.m_petObj.baseId, self.m_petSkillObj.groupId, self.m_itemId1)
end

function NCPetSkillUp:onClickUp2()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 道具2升级
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqSkillUpgrade(self.m_petObj.baseId, self.m_petSkillObj.groupId, self.m_itemId2)
end

-- 提升1级:当前等级升满
function NCPetSkillUp:onClickUp3()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.canUp3 ~= true then
		return
	end
	self.canUp3 = false
	local exp = 0
	local tInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId1))
	if tInfo then
		exp = tonumber(tInfo:getProperty('para1'))
	end
	if not exp or exp <= 0 then
		return
	end
	local count = NCPetBaseInfo:getPetSkillUpNeedExpCount(self.m_petSkillObj, exp)
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqSkillUpgrade(self.m_petObj.baseId, self.m_petSkillObj.groupId, self.m_itemId1, count)
end

function NCPetSkillUp:onUpgrade()
	self:updateView(true)
	self._updateSkill = true
end

function NCPetSkillUp:onEnter()
	self.noticeCenter:listen(NightCityEvents.NightPetSkillOnUpgrade, self.onUpgrade, self)
end

function NCPetSkillUp:onExit()
	self.noticeCenter:ignoreScope(self)
	if self._updateSkill then
		self.noticeCenter:trigger(NightCityEvents.NightPetUpdateDetailSkill)
	end
	self:unscheduleUp()
end

return NCPetSkillUp