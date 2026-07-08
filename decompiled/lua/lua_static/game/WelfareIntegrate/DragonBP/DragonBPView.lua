--巨龙bp 界面
local DragonBPView = class("DragonBPView", function() return    cc.Layer:create() end)


function DragonBPView.create(viewSize)
	local view = DragonBPView.new()
    Drequire("game.WelfareIntegrate.DragonBP.DragonBPView_ui"):create(view, 0,viewSize)
    if view:initView() then return view end	
end
function DragonBPView:initTableViewByOwner()
	local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:createView(self.ui, "m_tableViewLevel", "game.WelfareIntegrate.DragonBP.DragonBPLevelCell", 1, 8, "DragonBPLevelCell")
	TableViewSmoker:createView(self.ui, "m_tableViewTask", "game.WelfareIntegrate.DragonBP.DragonBPTaskCell", 1, 8, "BattlePassTaskCell")
end

function DragonBPView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "57581_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	registerTouchHandler(self)
	self:setTouchEnabled(true)
	self.controller = require("game.WelfareIntegrate.DragonBP.DragonBPController").getInstance()
	self.controller:reqData()
	
	self.controller.curTag = -1
	self.taskBtnBgArr = {"BTN_yeqian01.png","BTN_yeqian02.png"}

	self.ui.m_nodeTask:setPositionY(-self.ui.m_nodeTask:getContentSize().height)
	self.ui.m_tableViewLevel:setBounceable(false)
	self.ui.m_btnDown:setZOrder(1)
   --叹号说明
  
	self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.controller.activityId, "help")
	
	self.ui.m_btnHelp:setVisible(self.desc ~= "")
	
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_nodeTab:setPositionY(Cocos_iPhoneXBottomSpace)
		self.ui.m_tableViewTask:setPositionY(self.ui.m_tableViewTask:getPositionY() + Cocos_iPhoneXBottomSpace) 
		self.ui.m_btnDown:setPositionY(self.ui.m_btnDown:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_taskBg:setPositionY(self.ui.m_taskBg:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_nodeBottom:setPositionY(15)
	end



	return true
end

function DragonBPView:refreshUI()
    -- 更新顶部
	self:refreshTop()

	-- 刷新等级数据
	self:refreshLevel()
	
	-- 更新任务
	self:refreshTask(self.controller.curTag, false)

	---小红点
	for i=1,2 do
		local _count = self.controller:getCanGetRewardCount(i)
		self.ui["m_redDotNode"..i]:setVisible(_count > 0)
		self.ui["m_redDotLabel"..i]:setString(_count)
	end
end


-- 更新顶部
function DragonBPView:refreshTop()
	-- 等级
	local _frameLevel = nil
	if self.controller.isSuperVipUnlock then
		_frameLevel = CCLoadSprite:call("getSF", "PlayerInsignia_Gold.png")
	elseif self.controller.isVipUnlock then
		_frameLevel = CCLoadSprite:call("getSF", "PlayerInsignia_Silver.png")
	end
	-- if _frameLevel then
	-- 	--self.ui.m_sprLevel:setSpriteFrame(_frameLevel)
	-- end
    -- if self.controller.isVipUnlock or self.controller.isSuperVipUnlock then
    --     self.ui.m_nodeEffect:removeAllChildren()   
	--     local params = {}
	-- 	params.tblParticles = {"zhaiyue_guang1.plist"}
	-- 	params.tblPositions = {cc.p(0,0)}
	-- 	params.isCreateNewParNode = true
	-- 	self.ui.m_nodeEffect:addChild(createParticlesNode(params))	
    -- end

	self.ui.m_labelLevel:setString(getLang("52044978")..self.controller.level)	

	-- 经验进度
    if self.controller.level >= #self.controller.levelData then
		self.ui.m_labelProcess:setString("")
		self.ui.m_sprProcess:setScaleX(1)
	else
		local _cur = atoi(self.controller.exp)
		local _max = atoi(self.controller.levelData[self.controller.level + 1].curLevelPoint)
		if self.controller.level > 0 then
			_max = _max - atoi(self.controller.levelData[self.controller.level].curLevelPoint)
		end
		self.ui.m_labelProcess:setString(getLang("176193", _cur, _max))	--176193={0}/{1}

		if _max > 0 then
			local _process = _cur / _max
			_process = math.max(0, _process)
			_process = math.min(1, _process)
			self.ui.m_sprProcess:setScaleX(_process)
		end
    end
end

-- 更新等级
function DragonBPView:refreshLevel()
	self.ui:setTableViewDataSource("m_tableViewLevel",  self.controller.levelData)

	-- 滚动到第一个可领取奖励的等级或者当前已解锁等级
    local offest = self.ui.m_tableViewLevel:getContentOffset()
	local level = self.controller.level
	for _,v in ipairs(self.controller.levelData or {}) do
		if self.controller.level >= v.level then
			local _isGet = false
			for _,vv in ipairs(v.rewards or {}) do
				if vv.state == 1 then
					level = v.level
					_isGet = true
					break
				end
			end
			if _isGet then break end
	   end
	end
	--Dprint('DragonBPView:gotoCanRewardFloor', self.controller.level, level)
    level = level - 1
	level = level < 0 and 0 or level
	local y = self.ui.m_tableViewLevel:getViewSize().height - self.ui.m_tableViewLevel:getContentSize().height 
	y = y + level * 150    
    self.ui.m_tableViewLevel:setContentOffset(cc.p(offest.x, y))
end

-- 更新任务
function DragonBPView:refreshTask(tag, state)
	if tag < 1 or tag > 3 then return end

	self.ui.m_tableViewTask:setVisible(tag ~= 3)
	local _data = self.controller:getTaskForShow(tostring(tag))
	if _data then
		self.ui:setTableViewDataSource("m_tableViewTask", _data)
	end

	if state then
		for i = 1, 2 do
			self.ui["m_sprTaskArrow" .. i]:setVisible(i ~= tag)
			CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btnTask" .. i], self.taskBtnBgArr[i == tag and 1 or 2])
		end
		self:onSlide(tag)
	else
		for i = 1, 2 do
			self.ui["m_sprTaskArrow" .. i]:setVisible(true)
			CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btnTask" .. i], self.taskBtnBgArr[2])
		end
    end
end

-- 任务抽屉
function DragonBPView:onSlide(tag)
	self.ui.m_nodeTask:stopAllActions()
	if self.ui.m_nodeTask:getPositionY() ~= 0 then
		local toPos = cc.p(self.ui.m_nodeTask:getPositionX(), 0)
		local moveto = cc.MoveTo:create(0.4, toPos)
		self.ui.m_nodeTask:runAction(moveto)
		self.controller.curTag = tag;
		self.ui["m_sprTaskArrow" .. tag]:setVisible(false)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btnTask" .. tag], self.taskBtnBgArr[1])
	elseif self.controller.curTag == tag then
		self.ui.m_nodeTask:setPositionY(-1)
		local toPos = cc.p(self.ui.m_nodeTask:getPositionX(),-self.ui.m_nodeTask:getContentSize().height)
		local moveto = cc.MoveTo:create(0.4, toPos)
		self.ui.m_nodeTask:runAction(moveto)
		self.controller.curTag = -1;

		self.ui["m_sprTaskArrow" .. tag]:setVisible(true)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btnTask" .. tag], self.taskBtnBgArr[2])
	else
		self.controller.curTag = tag;
	end
end

-- 更新倒计时
function DragonBPView:refreshTime(dt)
	if self.v_endTime then
		if self.v_endTime > 0 then
			if self.controller.taskOverTime and self.controller.taskOverTime > getTimeStamp() then
				local _stamp = self.controller.taskOverTime - getTimeStamp()
				self.ui.m_labelTime:setString(CC_SECTOA(_stamp))
			else
				local _stamp = self.v_endTime - getWorldTime()
				if self.controller.taskOverTime and self.controller.taskOverTime > 0 then
					self.ui.m_labelTime:setString(getLang("182084", CC_SECTOA(_stamp)))	--182084=剩余领奖时间：{0}
				else
					self.ui.m_labelTime:setString(CC_SECTOA(_stamp))
				end
			end
		else
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
			self.ui.m_labelTime:setVisible(false)
		end
	end
end

function DragonBPView:showScoreFlyAni(dict)
	local data = dictToLuaTable(dict)
	local startPos = cc.p(data.startX,data.startY)
	self.ui.m_effectNode:setZOrder(999)
	self.ui.m_effectNode:removeAllChildren()
	
	local aniNode = cc.Node:create()
    self.ui.m_effectNode:addChild(aniNode)
    local fromPos = self.ui.m_effectNode:convertToNodeSpace(startPos)
    local toPos = cc.p(0,0)
    local moveto = cc.MoveTo:create(0.4, toPos)
    aniNode:setPosition(fromPos)
    local params = {}
    params.isCreateNewParNode = true
    params.tblParticles = {"ying_expF_3_gold.plist"}
    aniNode:addChild(createParticlesNode(params))
    local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.Hide:create())
    aniNode:runAction(action)
end

-- 点击信息
function DragonBPView:onClickBtnInfo()
	local params = {}
    params.title = getLang("108730")	--108730=说明
    params.info = getLang("350253")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 点击打开宝箱
function DragonBPView:onClickBtnOpen()
	local view = Drequire("game.activity.battlepass6.BattlePassBoxView").create()
	PopupViewController:addPopupInView(view)
end

-- 点击进阶试炼
function DragonBPView:onClickBtnVip()
    local view = Drequire("game.WelfareIntegrate.DragonBP.DragonBPPayView").create()
    PopupViewController:addPopupView(view) 
end

-- 点击任务
function DragonBPView:onClickBtnTask(pSender, event)
	-- if self.controller:isTaskOverTime() then
	-- 	-- 660705=领主试炼已结束，无法继续任务，请尽快开启宝箱并领取奖励！
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("660705"))
	-- 	return
	-- end
	local tag = pSender:getTag()

	if tag < 1 or tag > 3 then return end

	self:refreshTask(tag, true)
end

-- 点击预览
function DragonBPView:onClickBtnPreview( )
	local data = {
        {title = "52044979", icon = "PlayerInsignia_Gold", rewards = self.controller:getRewardsByType(3)},   --664002=黄金令牌
       
        {title = "52044977", icon = "PlayerInsignia_stone", rewards = self.controller:getRewardsByType(1)},  --664000=青铜令牌
    }
    local view = Drequire("game.activity.battlepass6.BattlePassPreView").create(data)
    PopupViewController:addPopupView(view)
end

-- 点击下拉
function DragonBPView:onClickBtnDown()

	if self.ui.m_nodeTask:getPositionY() == 0 then
		self:onSlide(self.controller.curTag)
	end
end

-- 更新vip状态
function DragonBPView:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
		if id == self.controller.exchangeId then
			self.controller.isVipUnlock = true
		elseif id == self.controller.superExchangeId then
			self.controller.isSuperVipUnlock = true
		end
		self:refreshUI()
		self.controller:reqData()
	end
end

function DragonBPView:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActivitiesBattlePass_refresh")
	registerScriptObserver(self, self.showScoreFlyAni, "FestivalActivitiesBattlePass_flyAction")
	registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:refreshTime(dt)
	end, 1, false))

end

function DragonBPView:onExit()	
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_refresh")
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_flyAction")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function DragonBPView:onTouchBegan(x, y)
    if touchInside(self.ui.m_taskBg, x, y) and self.ui.m_nodeTask:getPositionY() == 0 then
        self.ui.m_tableViewLevel:setTouchEnabled(false)
        return true
    end
    return false
end

function DragonBPView:onTouchMoved(x, y)
end

function DragonBPView:onTouchEnded(x, y)
	self.ui.m_tableViewLevel:setTouchEnabled(true)
end
function DragonBPView:onClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desc))
	PopupViewController:addPopupView(view)
end

return DragonBPView
