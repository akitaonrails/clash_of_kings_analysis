-- 巨龙战役结算页面
local DragonPrizeGetViewLua = class("DragonPrizeGetViewLua",
	function()
		return PopupBaseView:create()
	end
)
DragonPrizeGetViewLua.__index = DragonPrizeGetViewLua

local DragonPrizeRewardCell = class("DragonPrizeRewardCell", function()
	return CCTableViewCell:new()
end)
function DragonPrizeGetViewLua:create(params)
	local view = DragonPrizeGetViewLua.new()
	utils.getExtendClass( "Template_ui" ):create(view,"DragonBattleRewardNew.ccbi",0,nil,true,{"onGetClick"})
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonPrizeGetViewLua:initView(prizeData)
	CCLoadSprite:doResourceByCommonIndex(512, true)
	CCLoadSprite:doResourceByCommonIndex(502, true)
	CCLoadSprite:doResourceByCommonIndex(505, true)
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local btnName = serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL and getLang("confirm") or getLang("140205")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getPrizeBtn, btnName)
	self.ui.m_getPrizeBtn:setVisible(false)
	self.m_listData = {}
	self:initTableView()

	self.isDragonWarmUp = GlobalData:call("shared"):getProperty("isDragonWarmUp")
	if table.isNilOrEmpty(prizeData) then
		self.dbs11Ctrl:reqDragonComfirmReward()
	else
		self:getRewardDataBack(prizeData)
	end
	registerTouchHandler(self)
	return true
end

function DragonPrizeGetViewLua:addWinParticleEffect()
	local par1 = ParticleController:call("createParticle", "DragonBattleRewards_win_0")
	local par2 = ParticleController:call("createParticle", "DragonBattleRewards_win_1")
	self.ui.m_winEffectNode:addChild(par1)
    self.ui.m_winEffectNode:addChild(par2)
end

function DragonPrizeGetViewLua:addLoseParticleEffect()
	local par2 = ParticleController:call("createParticle", "DragonBattleRewards_lost")
    self.ui.m_loseEffectNode:addChild(par2)
end

function DragonPrizeGetViewLua:comfirmRewardCallBack(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end
	self:getRewardDataBack(tbl)
end

function DragonPrizeGetViewLua:getRewardDataBack(prizeData)
	local isWin = prizeData.isWin == "1"
	if not string.isNilOrEmpty(prizeData.isWin) then
		local titleStr = _lang("140202")
		if isWin then
			self:addWinParticleEffect()
		else
			titleStr = self.isDragonWarmUp and _lang("9711082") or _lang("140203")
			self:addLoseParticleEffect()
		end
		self.ui.m_titleLabel:setString(titleStr)
		self.ui.m_winNode:setVisible(isWin)
		self.ui.m_loseNode:setVisible(not isWin)
	end
	
	if prizeData.reward then
		local dataArr = prizeData.reward
		if #dataArr > 0 then
			self:updateRewardData(dataArr)
		else
			if not string.isNilOrEmpty(prizeData.isWin) then
				local resultType = isWin == "1" and 1 or 2
				local dict = CCDictionary:create() 
				dict:setObject(CCInteger:create(resultType), "resultType")
				onFireEvent("onGetDragonBattleReward", dict)
			end
		end
	end

	local strDesc = ""
    local score = atoi(prizeData.score) or 0
    local teamRank = atoi(prizeData.teamRank) or 0
    local teamScore = atoi(prizeData.teamScore) or 0
    local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		strDesc = _lang_2("5200141", tostring(score), tostring(teamScore))
	else
		if self.isDragonWarmUp then
			strDesc=_lang_2("9711083", tostring(score), tostring(teamScore))
		else
			strDesc=_lang_1("140204", tostring(score))
		end
	end
	-- self.ui.m_descLabel:setString(strDesc)
	strDesc = "<s 18><c 522d26ff>"..strDesc
	self:setLogDesc(strDesc)
end

function DragonPrizeGetViewLua:getRewardCallBack(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end
	local function confirmFunc()
		self.dbs11Ctrl:reqDragonBattleLeave()
	end
	if tbl.done and tbl.done == "1" then
		if tbl.reward then
			GCMRewardController:call("getInstance"):call("retReward2", tbl.reward, true)
			runTimeDelayFunc(self, confirmFunc, 0.5) 
		end
	else
		YesNoDialog:call("show", getLang("140207"), cc.CallFunc:create(confirmFunc))
	end
end

function DragonPrizeGetViewLua:updateRewardData(dataArr)
	self.m_listData = dataArr or {}
	self.m_tableView:reloadData()
end

function DragonPrizeGetViewLua:onGetClick()
	GameController:call("getInstance"):call("showWaitInterface")
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		self.dbs11Ctrl:reqDragonBattleLeave()
	else
		self.dbs11Ctrl:reqDragonGetCommand()
	end
end

function DragonPrizeGetViewLua:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
	delegate.numberOfGridsInCell = function(tab) return 1 end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function DragonPrizeGetViewLua:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_listData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = DragonPrizeRewardCell:create()
    end
    cell:refreshCell(self.m_listData[luaIdx], idx)
    return cell
end

function DragonPrizeGetViewLua:numberOfCellsInTableView()
    return #self.m_listData
end

function DragonPrizeGetViewLua:gridSizeForTable()
    return 530, 80
end

function DragonPrizeGetViewLua:setLogDesc(text)
	self.ui.m_infoList:removeAllChildren()
	local width = self.ui.m_infoList:getContentSize().width
	local ContentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
    ContentLabel:setAnchorPoint(cc.p(0, 0))

	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(self.ui.m_infoList:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.ui.m_infoList:addChild(scrollView)
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(ContentLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = ContentLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, self.ui.m_infoList:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end

	return ContentLabel
end

function DragonPrizeGetViewLua:onEnter()
	registerScriptObserver(self, self.comfirmRewardCallBack, 'MSG_DRAGON_COMFIRMREWARDBACK')
	registerScriptObserver(self, self.getRewardCallBack, 'MSG_DRAGON_GETREWARDBACK')
	registerScriptObserver(self, self.updateRewardData, 'MsgDragonBattleGetReward')   
end

function DragonPrizeGetViewLua:onExit()
	unregisterScriptObserver(self, 'MSG_DRAGON_COMFIRMREWARDBACK')
	unregisterScriptObserver(self, 'MSG_DRAGON_GETREWARDBACK')
	unregisterScriptObserver(self, 'MsgDragonBattleGetReward')
end

function DragonPrizeGetViewLua:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchLayer, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end
	return false
end

function DragonPrizeGetViewLua:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

--------------------------------------------------------------------------
function DragonPrizeRewardCell.create(info, idx)
	local ret = DragonPrizeRewardCell.new()
	utils.getExtendClass( "Template_ui" ):create(ret,"DragonBattleRewardNewCell.ccbi",0,nil,true)
    ret:initView(info, idx)
    return ret
end

function DragonPrizeRewardCell:initView(info, idx)
	self.ui.m_nameTxt:setSystemFontSize(20)
	self.ui.m_numTxt:setSystemFontSize(20)
	self:setLabelColor(213, 233, 247)
	return true
end

function DragonPrizeRewardCell:refreshCell(info, idx)
	local name = ""
	local icon  = ""

	local rewardType = tonumber(info.type) or 0
	local value = tonumber(info.value) or 0
    local id = 0
	if rewardType == RewardTypeConfig.R_GOODS then
        local valueObj = info.value
        id = tonumber(valueObj.id) or 0
		name = RewardController:call("getNameByType", rewardType, id)
		icon = RewardController:call("getPicByType", rewardType, id)
        value = tonumber(valueObj.num) or 0
	elseif rewardType == RewardTypeConfig.R_EFFECT then
		name = CCCommonUtilsForLua:call("getNameById", tostring(value))
		if name == "" then
			if value == 502600 then
				name = getLang("138074")
			elseif value == 502601 then
				name = getLang("138075")
			elseif value == 502602 then
				name = getLang("138076")
			end
		end
		icon = CCCommonUtilsForLua:call("getICon", tostring(value))
		value = 1
	else
		if rewardType == RewardTypeConfig.R_DRAGON_MODEL then
			name = getLang("140357")
		elseif rewardType == RewardTypeConfig.R_DRAGON_RING then
			name = getLang("140358")
		else 
			name = RewardController:call("getNameByType", rewardType, id)
		end
		icon = RewardController:call("getPicByType", rewardType, value)
	end
	self.ui.m_nameTxt:setString(name)

	local t = "X" .. CC_CMDITOA(value)
    if rewardType == RewardTypeConfig.R_EFFECT then t = "" end
	self.ui.m_numTxt:setString(t)
	self.ui.m_numTxt:setPositionX(self.ui.m_numTxt:getPositionX() + 60)

	local color = 2
	if rewardType == RewardTypeConfig.R_GOODS then
        local toolInfo = ToolController:call("getToolInfoByIdForLua", id)
        if toolInfo then
        	color = toolInfo:getProperty("color")
        end
    elseif (rewardType == RewardTypeConfig.R_EFFECT or rewardType == RewardTypeConfig.R_CRYSTAL or rewardType == RewardTypeConfig.R_WIN_POINT 
    			or rewardType == RewardTypeConfig.R_GOLD or rewardType == RewardTypeConfig.R_DRAGON_MODEL or rewardType == RewardTypeConfig.R_DRAGON_RING) then
    	color = 5
    end
    local colorBg = CCCommonUtilsForLua:call("getToolBgByColor", color)
    local iconBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 60, true)
    self.ui.m_iconNode:addChild(iconBg, -100)

    local spr = CCLoadSprite:call("createSprite", icon)
    CCCommonUtilsForLua:setSpriteMaxSize(spr, 50)
    self.ui.m_iconNode:addChild(spr)
end

function DragonPrizeRewardCell:setLabelColor(r, g, b)
	self.ui.m_nameTxt:setColor(cc.c3b(r, g, b))
	self.ui.m_numTxt:setColor(cc.c3b(r, g, b))
end
--------------------------------------------------------------------------

return DragonPrizeGetViewLua
