--[[
	领地辅助界面
	2019.9.19   Awen
]]
local CityAssistView = class("CityAssistView", function() return PopupBaseView:create() end)
local CityAssistController = require("game.city.CityAssistController").getInstance()

local WEEK_CARD_ID = "762631"
local EFFECT_VALUE_DRAGON_TOWER = 6000 -- 付费用：龙塔试炼（含扫荡）奖励提高
local EFFECT_VALUE_HERO_PVE = 6001 -- 付费用：英雄试炼（含扫荡）奖励提高

local TITLE_HEIGHT = 40
local ITEM_HEIGHT = 200
------------------------------------------ CityAssistView：主界面 Start --------------------------------------------
function CityAssistView.create()
	local view = CityAssistView.new()
	Drequire("game.city.CityAssistView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function CityAssistView:initView()
	Dprint("CityAssistView:initView", getTimeStamp())
    CCLoadSprite:call("loadDynamicResourceByName", "CityAssist_face")    
	CCLoadSprite:call("doResourceByCommonIndex", 101, true)
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	loadLuaResource("Imperial/Imperial_22.plist")
	
	self.ui.m_nodeWorking:setVisible(false)
	return true
end

-- 刷新顶部
function CityAssistView:refreshTop()
	-- 刷新体力
	local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
	local total = CCCommonUtilsForLua:call("getFinalStamineMax")
	local _process = math.min(1, (math.max(0, stamina / total)))
	self.ui.m_sprHp:setScaleX(_process)
	self.ui.m_labelHp:setString(stamina .. "/" .. total)

	-- 是否激活周卡
	if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
		if CCCommonUtilsForLua:call("getEffectLeftTimeByNum", EFFECT_VALUE_HERO_PVE) > 0
			or CCCommonUtilsForLua:call("getEffectLeftTimeByNum", EFFECT_VALUE_DRAGON_TOWER) > 0
		then
			self.ui.m_btnCard:setVisible(false)
			local _desc = getLang("660715")	--660715=已激活特权周卡，享受英雄/龙塔试炼奖励翻倍
			local _data = MonthCardController.getInstance():getMonthcardInfo(WEEK_CARD_ID)
			local _total = atoi(_data.mCount)
			local _getTimes = atoi(_data.mTimes)
			if _total > _getTimes then
				_desc = string.format("%s\n%s", _desc, getLang("660716", tostring(_total - _getTimes)))	--660716=周卡剩余时间：{0}
			end
			self.ui.m_labelDesc:setString(_desc)
		else
			self.ui.m_btnCard:setVisible(true)
			self.ui.m_labelDesc:setString(getLang("660580"))	--660580=购买特权周卡即可享受英雄试炼、龙塔奖励 翻倍！
		end
	else
		self.ui.m_btnCard:setVisible(false)
	end
	self.ui.m_btnCard:setVisible(false)
	self.ui.m_labelDesc:setVisible(false)
end

function CityAssistView:refreshItems()
	Dprint('CityAssistView:refreshItems')
	self.v_data = CityAssistController:getData()
	if self.v_data == nil then return end

	self:refreshBtn()

	-- 
	local _viewSize = self.ui.m_nodeList:getContentSize()
	self.m_tableView = cc.TableView:create(_viewSize)

	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_nodeList:addChild(self.m_tableView)

    self.m_tableView:reloadData()
    self.m_tableView:setContentOffset(cc.p(0, _viewSize.height - self.m_tableView:getContentSize().height))
end

function CityAssistView:refreshBtn()
	local _isWork = false
	for _,v in ipairs(self.v_data or {}) do
		for _,vv in ipairs(v.items or {}) do
			if vv.isOpen == 1 then
				if (vv.showType == "1" and atoi(vv.cur) < atoi(vv.target))
					or (vv.showType == "2" and getTimeStamp() > atoi(vv.stamp))
				then
					_isWork = true
					break
				end
			end
		end
		if _isWork then break end
	end
	Dprint('CityAssistView:refreshBtn', tostring(_isWork))
	self.ui.m_btnWork:setEnabled(_isWork)
end

function CityAssistView:cellSizeForTable(tab, idx)
    Dprint("CityAssistView-table:cellSizeForTable", idx)
    idx = idx + 1
	if self.v_data == nil or (idx > #self.v_data) then
		return 0, 0
	end
	local _data = self.v_data[idx]
	if _data and _data.items then
		return 640, TITLE_HEIGHT + math.ceil((#_data.items) / 4) * ITEM_HEIGHT
	end
	return 640, TITLE_HEIGHT
end

function CityAssistView:tableCellAtIndex(tab, idx)
    idx = idx + 1
    if (idx > #self.v_data) then
		return nil
	end

	local cell = tab:dequeueCell()
    if cell then
		cell:setData(self.v_data[idx])
	else
		cell = Drequire("game.city.CityAssistTitleCell"):create(self.v_data[idx])
	end
	return cell
end

function CityAssistView:numberOfCellsInTableView(tab)
	if self.v_data then
		return #self.v_data
	end
	return 0
end

-- 执行任务
function CityAssistView:doTask()
	if self.v_startStamp then
		local _delay = cc.DelayTime:create(1)
		local _callback = cc.CallFunc:create(function() self:startTask() end)
		local _seq = cc.Sequence:create(_delay, _callback)
		self:stopAllActions()
		self:runAction(_seq)
	else
		self:startTask()
	end
end

function CityAssistView:delayDoTask(data)
	if data then
		local _delayTime = tolua.cast(data, "CCString"):getCString()
		local _delay = cc.DelayTime:create(tonumber(_delayTime) or 1)
		local _callback = cc.CallFunc:create(function() self:startTask() end)
		local _seq = cc.Sequence:create(_delay, _callback)
		self:stopAllActions()
		self:runAction(_seq)
	end
end

-- 开始执行任务
function CityAssistView:startTask()
	self.v_startStamp = getTimeStamp()
	local _groupIndex = CityAssistController:doTask()

	if self.m_tableView and _groupIndex then
		local _viewSize = self.ui.m_nodeList:getContentSize()
		local _offsetHeight = 0
		for i = 1, _groupIndex - 1 do
			local _, _groupHeight = self:cellSizeForTable(nil, i - 1)
			_offsetHeight = _offsetHeight + _groupHeight
		end
		Dprint('CityAssistView:doTask', _groupIndex, _offsetHeight)
		self.m_tableView:setContentOffset(cc.p(0, _viewSize.height - self.m_tableView:getContentSize().height + _offsetHeight))
	end	
end

-- 刷新正在执行的任务描述
function CityAssistView:refreshWorkingDesc(data)
	if data then
        local _name = tolua.cast(data,"CCString"):getCString()
		self.ui.m_labelWoking:setString(getLang("660590", getLang(_name)))	--660590=小公主 正在处理{0}
    end
end

-- 结束任务
function CityAssistView:endTask()
	self.ui.m_nodeWorking:setVisible(false)
end

function CityAssistView:onEnter()
	self:setTitleName(getLang("660583"))	--660583=领地辅助
	self:refreshTop()

	registerScriptObserver(self, self.refreshItems, "CityAssistView:refreshItems")
	registerScriptObserver(self, self.doTask, "CityAssistView:doTask")
	registerScriptObserver(self, self.delayDoTask, "CityAssistView:delayDoTask")
	registerScriptObserver(self, self.endTask, "CityAssistView:endTask")
	registerScriptObserver(self, self.refreshWorkingDesc, "CityAssistView:refreshWorkingDesc")
	registerScriptObserver(self, self.refreshBtn, "CityAssistView:refreshBtn")
	registerScriptObserver(self, self.doTask, "msg.new.time.rwd.end")
end

function CityAssistView:onExit()
	unregisterScriptObserver(self, "CityAssistView:refreshItems")
	unregisterScriptObserver(self, "CityAssistView:doTask")
	unregisterScriptObserver(self, "CityAssistView:delayDoTask")
	unregisterScriptObserver(self, "CityAssistView:endTask")
	unregisterScriptObserver(self, "CityAssistView:refreshWorkingDesc")
	unregisterScriptObserver(self, "CityAssistView:refreshBtn")
	unregisterScriptObserver(self, "msg.new.time.rwd.end")
end

-- 点击加体力
function CityAssistView:onClickBtnHp()
	Dprint('CityAssistView:onClickBtnHp')
	local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, CCDictionary:create(), "137565")
	PopupViewController:addPopupInView(view)
end

-- 点击月卡
function CityAssistView:onClickBtnCard()
	MonthCardController.getInstance():monthCardOrders("MonthCardView", CCString:create("762631"))
end

-- 点击快速完成
function CityAssistView:onClickBtnWork()
	self.ui.m_btnWork:setEnabled(false)

	-- 播放spine和粒子动画
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "skinparticle/fanshu.json"
	local atlas = dpath .. "sk_CityAssistSpine_face.atlas"
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then 
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then 
			self.ui.m_nodeWorking:setVisible(true)
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, actionName, true)
			self.ui.m_nodeAnim:removeAllChildren()
			self.ui.m_nodeAnim:addChild(animationObj)

			for i = 1, 3 do
				local plistPath = dpath .. "skinparticle/fanshu_lizi_" .. i .. ".plist"
				local particle = ParticleController:call("createParticleForLua", plistPath)
				if particle then
					particle:setPositionY(50)
					self.ui.m_nodeAnim:addChild(particle)
				end
			end
		end
	end

	self:doTask()
end

return CityAssistView