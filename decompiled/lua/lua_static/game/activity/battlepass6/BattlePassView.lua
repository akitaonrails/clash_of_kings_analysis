--[[ 
	领主试炼界面
    2019.8.26   Awen
 ]]
local BattlePassView = class("BattlePassView", function() return PopupBaseView:create() end)
local BattlePassController = require("game.activity.battlepass6.BattlePassController").getInstance()

function BattlePassView.create()
	local view = BattlePassView.new()
    Drequire("game.activity.battlepass6.BattlePassView_ui"):create(view, 1)
    if view:initView() then return view end	
end

function BattlePassView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	registerTouchHandler(self)
	self:setTouchEnabled(true)
	
	BattlePassController:reqData()
	
	BattlePassController.curTag = -1
	self.taskBtnBgArr = {"BTN_yeqian01.png","BTN_yeqian02.png"}

	self.ui.m_nodeTask:setPositionY(-self.ui.m_nodeTask:getContentSize().height)
	self.ui.m_tableViewLevel:setBounceable(false)
	self.ui.m_btnDown:setZOrder(1)

	local act = ActivityController:call("getActObj", tostring(57394))
	if act then
		self.ui.m_labelTitle:setString(act:getProperty("name"))
		self.ui.m_labelSeason:setString(act:getProperty("desc"))
		self.ui.m_labelSeason2:setString(getLang(act:getProperty("desc_info")))
		self.v_endTime = act:getProperty("endTime")
	end

	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_nodeTab:setPositionY(Cocos_iPhoneXBottomSpace)
		self.ui.m_tableViewTask:setPositionY(self.ui.m_tableViewTask:getPositionY() + Cocos_iPhoneXBottomSpace) 
		self.ui.m_btnDown:setPositionY(self.ui.m_btnDown:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_taskBg:setPositionY(self.ui.m_taskBg:getPositionY() + Cocos_iPhoneXBottomSpace)
	end

	if isFunOpenByKey("battlepass_box_hide") then
		self.ui.m_nodeBox:setVisible(false)
		local offest = 190
		self.ui.m_nodeInfo:setPositionX(-offest)
		local dimensions = self.ui.m_labelSeason2:getDimensions()
		self.ui.m_labelSeason2:setDimensions(dimensions.width + offest, dimensions.height)
	end

	return true
end

function BattlePassView:refreshUI()
	-- 更新道具数量
	self:refreshGoods()

	-- 更新顶部
	self:refreshTop()

	-- 刷新等级数据
	self:refreshLevel()
	
	-- 更新任务
	self:refreshTask(BattlePassController.curTag, false)

	---小红点
	for i=1,2 do
		local _count = BattlePassController:getCanGetRewardCount(i)
		self.ui["m_redDotNode"..i]:setVisible(_count > 0)
		self.ui["m_redDotLabel"..i]:setString(_count)
	end
end

-- 更新道具数量
function BattlePassView:refreshGoods()
	local _goods = BattlePassController:getGoodsArray()
	if _goods == nil or #_goods < 2 then
		return
	end
	 
	local function getCount(itemId)
		local info = ToolController:call("getToolInfoByIdForLua",atoi(itemId))
		local count = info ==nil and 0 or info:call("getCNT")
		return count
	end
	self.ui.m_labelBox:setString('x'..getCount(_goods[1]))
	self.ui.m_labelKey:setString(getCount(_goods[2]))
end

-- 更新顶部
function BattlePassView:refreshTop()
	-- 等级
	local _frameLevel = nil
	if BattlePassController.isSuperVipUnlock then
		_frameLevel = CCLoadSprite:call("getSF", "PlayerInsignia_Gold.png")
	elseif BattlePassController.isVipUnlock then
		_frameLevel = CCLoadSprite:call("getSF", "PlayerInsignia_Silver.png")
	end
	if _frameLevel then
		self.ui.m_sprLevel:setSpriteFrame(_frameLevel)
	end
    if BattlePassController.isVipUnlock or BattlePassController.isSuperVipUnlock then
        self.ui.m_nodeEffect:removeAllChildren()   
	    local params = {}
		params.tblParticles = {"zhaiyue_guang1.plist"}
		params.tblPositions = {cc.p(0,0)}
		params.isCreateNewParNode = true
		self.ui.m_nodeEffect:addChild(createParticlesNode(params))	
    end
	-- 最大等级 > 30  显示30
	local levelTxt = BattlePassController.level < BattlePassController.maxLevel and BattlePassController.level or BattlePassController.maxLevel
	self.ui.m_labelLevel:setString(levelTxt)	

	-- 经验进度
    if BattlePassController.level == BattlePassController.maxLevel then
		
		local level = BattlePassController:getLoopLevel();
		if level then
			local _cur = atoi(BattlePassController.exp)
			local _max = atoi(level.point)
			self.ui.m_labelProcess:setString(getLang("176193", _cur, _max));		
		else
			self.ui.m_labelProcess:setString("");		
		end
		self.ui.m_sprProcess:setScaleX(1)
	elseif BattlePassController.level > BattlePassController.maxLevel then
		
		local level = BattlePassController:getLoopLevel();
		if level then
			local _cur = atoi(BattlePassController.exp)
			local _max = atoi(level.point)
			self.ui.m_labelProcess:setString(getLang("176193", _cur, _max));		
		else
			self.ui.m_labelProcess:setString("");		
		end
		self.ui.m_sprProcess:setScaleX(1)
		
	else
		local _cur = atoi(BattlePassController.exp)
		local _max = atoi(BattlePassController.levelData[BattlePassController.level + 1].curLevelPoint)
		if BattlePassController.level > 0 then
			_max = _max - atoi(BattlePassController.levelData[BattlePassController.level].curLevelPoint)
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
function BattlePassView:refreshLevel()
	self.ui:setTableViewDataSource("m_tableViewLevel",  BattlePassController.levelData)

	-- 滚动到第一个可领取奖励的等级或者当前已解锁等级
    local offest = self.ui.m_tableViewLevel:getContentOffset()
	local level = BattlePassController.level
	for _,v in ipairs(BattlePassController.levelData or {}) do
		if BattlePassController.level >= v.level then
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
	Dprint('BattlePassView:gotoCanRewardFloor', BattlePassController.level, level)
    level = level - 1
	level = level < 0 and 0 or level
	level = level >= BattlePassController.maxLevel and BattlePassController.maxLevel - 1 or level
	local y = self.ui.m_tableViewLevel:getViewSize().height - self.ui.m_tableViewLevel:getContentSize().height 
	y = y + level * 150    
    self.ui.m_tableViewLevel:setContentOffset(cc.p(offest.x, y))
end

-- 更新任务
function BattlePassView:refreshTask(tag, state)
	if tag < 1 or tag > 3 then return end

	self.ui.m_tableViewTask:setVisible(tag ~= 3)
	local _data = BattlePassController:getTaskForShow(tostring(tag))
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
function BattlePassView:onSlide(tag)
	self.ui.m_nodeTask:stopAllActions()
	if self.ui.m_nodeTask:getPositionY() ~= 0 then
		local toPos = cc.p(self.ui.m_nodeTask:getPositionX(), 0)
		local moveto = cc.MoveTo:create(0.4, toPos)
		self.ui.m_nodeTask:runAction(moveto)
		BattlePassController.curTag = tag;
		self.ui["m_sprTaskArrow" .. tag]:setVisible(false)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btnTask" .. tag], self.taskBtnBgArr[1])
	elseif BattlePassController.curTag == tag then
		self.ui.m_nodeTask:setPositionY(-1)
		local toPos = cc.p(self.ui.m_nodeTask:getPositionX(),-self.ui.m_nodeTask:getContentSize().height)
		local moveto = cc.MoveTo:create(0.4, toPos)
		self.ui.m_nodeTask:runAction(moveto)
		BattlePassController.curTag = -1;

		self.ui["m_sprTaskArrow" .. tag]:setVisible(true)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btnTask" .. tag], self.taskBtnBgArr[2])
	else
		BattlePassController.curTag = tag;
	end
end

-- 更新倒计时
function BattlePassView:refreshTime(dt)
	if self.v_endTime then
		if self.v_endTime > 0 then
			if BattlePassController.taskOverTime and BattlePassController.taskOverTime > getTimeStamp() then
				local _stamp = BattlePassController.taskOverTime - getTimeStamp()
				self.ui.m_labelTime:setString(CC_SECTOA(_stamp))
			else
				local _stamp = self.v_endTime - getWorldTime()
				if BattlePassController.taskOverTime and BattlePassController.taskOverTime > 0 then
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

function BattlePassView:showScoreFlyAni(dict)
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
function BattlePassView:onClickBtnInfo()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local params = {}
    params.title = getLang("108730")	--108730=说明
    params.info = getLang("350253")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 点击打开宝箱
function BattlePassView:onClickBtnOpen()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.activity.battlepass6.BattlePassBoxView").create()
	PopupViewController:addPopupInView(view)
end

-- 点击进阶试炼
function BattlePassView:onClickBtnVip()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.activity.battlepass6.BattlePassPayView").create()
	PopupViewController:addPopupView(view)     
end

-- 点击任务
function BattlePassView:onClickBtnTask(pSender, event)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if BattlePassController:isTaskOverTime() then
		-- 660705=领主试炼已结束，无法继续任务，请尽快开启宝箱并领取奖励！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("660705"))
		return
	end
	local tag = pSender:getTag()
	Dprint("onClickBtnTask-----",tag, BattlePassController.curTag)
	if tag < 1 or tag > 3 then return end

	self:refreshTask(tag, true)
end

-- 点击预览
function BattlePassView:onClickBtnPreview( )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.activity.battlepass6.BattlePassPreView").create()
    PopupViewController:addPopupView(view)
end

-- 点击下拉
function BattlePassView:onClickBtnDown()
	Dprint("BattlePassView-----",tag,BattlePassController.curTag)
	if self.ui.m_nodeTask:getPositionY() == 0 then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self:onSlide(BattlePassController.curTag)
	end
end

-- 更新vip状态
function BattlePassView:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
		if id == BattlePassController.exchangeId then
			BattlePassController.isVipUnlock = true
		elseif id == BattlePassController.superExchangeId then
			BattlePassController.isSuperVipUnlock = true
		end
		self:refreshUI()
		BattlePassController:reqData()
	end
end

-- 领取
function BattlePassView:reqGetTaskReward(dict)
	if CCCommonUtilsForLua:isFunOpenByKey("battlepass_one_click") then
		BattlePassController:reqGetTaskReward(2, "", BattlePassController.curTag)
		return
	end
	local tbl = dictToLuaTable(dict)
	BattlePassController:reqGetTaskReward(2, tbl.taskId)
end

function BattlePassView:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActivitiesBattlePass_refresh")
	registerScriptObserver(self, self.showScoreFlyAni, "FestivalActivitiesBattlePass_flyAction")
	registerScriptObserver(self, self.reqGetTaskReward, "FestivalActivitiesBattlePass_getTaskReward")
	registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		if not tolua.isnull(self) then
			self:refreshTime(dt)
        end
	end, 1, false))
	self:refreshGoods()
end

function BattlePassView:onExit()	
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_refresh")
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_flyAction")
	unregisterScriptObserver(self, "FestivalActivitiesBattlePass_getTaskReward")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function BattlePassView:onTouchBegan(x, y)
    if touchInside(self.ui.m_taskBg, x, y) and self.ui.m_nodeTask:getPositionY() == 0 then
        self.ui.m_tableViewLevel:setTouchEnabled(false)
        return true
    end
    return false
end

function BattlePassView:onTouchMoved(x, y)
end

function BattlePassView:onTouchEnded(x, y)
	self.ui.m_tableViewLevel:setTouchEnabled(true)
end

return BattlePassView