local cmdCallBack = nil

local SearchView = class("SearchView",
	function()
		return PopupBaseView:create()
	end
)

SearchView.__index = SearchView

local SearchCell = class("SearchCell",
	function()
		return cc.TableViewCell:create()
	end
)

SearchCell.__index = SearchCell

local SearchPlayerInfoBtnView = class("SearchPlayerInfoBtnView",
	function()
		return PopupBaseView:create()
	end
)

SearchPlayerInfoBtnView.__index = SearchPlayerInfoBtnView

local SearchAllianceInfoView = class("SearchAllianceInfoView",
	function()
		return PopupBaseView:create()
	end
)

SearchAllianceInfoView.__index = SearchAllianceInfoView

local SearchPlayerCommand = class("SearchPlayerCommand", LuaCommandBase)
local SearchAllianceCommand = class("SearchAllianceCommand", LuaCommandBase)

local SEARCH_PLAYER_COMMAND = "search.player"
local SEARCH_ALLIANCE_COMMAND = "search.alliance"
local ALLIANCE_COMMENT_CHECK = "al.comment.check"

local AllianceCommentCheck = class("AllianceCommentCheck", LuaCommandBase)

function AllianceCommentCheck.create(allianceId,callback)
  local ret = AllianceCommentCheck.new()
  ret:initWithName(ALLIANCE_COMMENT_CHECK)
  ret:putParam("allianceId", CCString:create(allianceId))

  cmdCallBack = callback
  return ret
end

function AllianceCommentCheck:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= ALLIANCE_COMMENT_CHECK then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end
	cmdCallBack(params)
	--CCSafeNotificationCenter:postNotification(ALLIANCE_AL_HELPDATA_BACK, params)
	
	return true
end

function SearchPlayerCommand.create(key, page, callback)
    local ret = SearchPlayerCommand.new()
    ret:initWithName(SEARCH_PLAYER_COMMAND)
    ret:putParam("key", CCString:create(key))
    ret:putParam("page", CCInteger:create(page))
    cmdCallBack = callback
    --ret.callback=func
    return ret
end

function SearchAllianceCommand.create(key, page, callback)
    local ret = SearchAllianceCommand.new()
    ret:initWithName(SEARCH_ALLIANCE_COMMAND)
    ret:putParam("key", CCString:create(key))
    ret:putParam("page", CCInteger:create(page))
   	cmdCallBack = callback
    --ret.callback=func
    return ret
end

function SearchPlayerCommand:handleReceive( dict )

    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if cmdCallBack ~= nil then
		cmdCallBack(flag)
		cmdCallBack = nil
	end
    return true
end

function SearchAllianceCommand:handleReceive( dict )

    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if cmdCallBack ~= nil then
		cmdCallBack(flag)
		cmdCallBack = nil
	end
    return true
end

function SearchView:create()
	local ret = SearchView.new()
	if (ret:initView()) then
		return ret
	end
	return ret
end

function SearchView:initView()
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)
		CCLoadSprite:call("doResourceByCommonIndex", 7, true)
		CCLoadSprite:call("doResourceByCommonIndex", 205, true)
		CCLoadSprite:call("doResourceByCommonIndex", 307, true)

		local tbg = CCLoadSprite:call("createSprite", "technology_09.png")
		local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture())
		local maxHeight = cc.Director:sharedDirector():getIFWinSize().height;
		local curHeight = 0
		local isIosAndroidPad = CCCommonUtilsForLua:isIosAndroidPad()

		while(curHeight < maxHeight)
		do
			local  bg = CCLoadSprite:call("createSprite", "technology_09.png")
			bg:setAnchorPoint(ccp(0, 0))
			bg:setPosition(ccp(0, curHeight))
			tBatchNode:addChild(bg)
			curHeight = curHeight + bg:getContentSize().height
			if (isIosAndroidPad) then
				bg:setScale(2.4)
			end
		end
		self:addChild(tBatchNode)

		local tmpCCB = CCBLoadFile("SearchView_lua.ccbi", self)
		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
			end
		end
	  	tmpCCB:registerScriptHandler(onNodeEvent)
	  	self:addChild(tmpCCB)
		self:setContentSize(tmpCCB:getContentSize())
		local dh = maxHeight - 852
		if(isIosAndroidPad) then
			dh = maxHeight - 2048
		end
		self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
		self.m_listNode:setContentSize(CCSize(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))
		self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - dh)
		tBatchNode:setPositionY(tBatchNode:getPositionY() - dh)

		local spriteText = CCLoadSprite:call("createScale9Sprite", "world_title_3.png")
		if(isIosAndroidPad) then
			self.m_editBox = CCEditBox:create(cc.size(420*2.2, 44*2.2), spriteText)
		else
			self.m_editBox = CCEditBox:create(cc.size(420, 44), spriteText)
		end
		self.m_editBox:setMaxLength(100)
		self.m_editBox:setFontSize(24)
		self.m_editBox:setFontColor(cc.c3b(255, 255, 255))
		self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
		self.m_editBox:setInputFlag(cc.EDITBOX_INPUT_MODE_NUMERIC)
		self.m_editBox:setText("")
		self.m_editBox:setPlaceHolder("")
		self.m_editNode:addChild(self.m_editBox)
		self.m_playerData = {}
		self.m_allianceData = CCArray:create()
		self.m_allianceData:retain()
	 	local delegate = {}
	    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.m_listNode:getContentSize())
	    self.m_tableView:setDelegate(delegate)
	   	self.m_tableView:setDirection(kCCScrollViewDirectionVertical)
		self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
		self.m_listNode:addChild(self.m_tableView)

		self.m_loadingIcon = nil
		self.m_playerBtn:setEnabled(true)
		self.m_allianceBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.m_playerBtn, _lang("108101"))
		CCCommonUtilsForLua:setButtonTitle(self.m_allianceBtn, _lang("108102"))
		CCCommonUtilsForLua:setButtonTitle(self.m_searchBtn, _lang("115013"))
		self.m_waitInterface = nil
		self.m_page = 1
		self.m_playerNumPerPage = 0
		self.m_allianceNumPerPage = 0
		self.m_maxPlayerNum = 0
		self.m_maxAllianceNum = 0
		self.m_lastPlayerSearch = ""
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)
		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)
		return true
	end
	return false
end

function SearchView:onEnter()
	
	self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	--self:setTouchEnabled(true)
	self:setTitleName(getLang("113907"))

	if(self.m_page == 1) then
		self.m_playerBtn:setEnabled(false)
		self.m_allianceBtn:setEnabled(true)
		if(#self.m_playerData == 0) then
			self:generateTabView()
		else
			self:generateTabViewMore()
		end
	else
		self.m_playerBtn:setEnabled(true)
		self.m_allianceBtn:setEnabled(false)
		self:generateTabViewMore()
	end
	if(self.m_tableView) then
		self.m_tableView:setTouchEnabled(false)
		self.m_tableView:setTouchEnabled(true)
	end
end

function SearchView:onExit()
--	if self.m_allianceData then
--		self.m_allianceData:release()
--		self.m_allianceData = nil
--		MyPrint("exit",self.m_allianceData)
--	end
	if(self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self:removeLoadingAni()
	--self:setTouchEnabled(false)
end

function SearchView:onCleanup()
--	if self.m_allianceData then
--		self.m_allianceData:release()
--		self.m_allianceData = nil
--	end
	-- body
end
function SearchView:generateTabView()
	self.m_tableView:reloadData()
end

function SearchView:generateTabViewMore()
	if(self.m_tableView == nil) then
		return
	end
	local curOffsetY = self.m_tableView:getContentOffset().y
	local curMinOffsetY = self.m_tableView:minContainerOffset().y
	self.m_tableView:reloadData()
	local newMinOffsetY = self.m_tableView:minContainerOffset().y
	self.m_tableView:setContentOffset(ccp(0, newMinOffsetY - curMinOffsetY + curOffsetY))
end

function SearchView:onClickPlayerBtn(pSender, pCCControlEvent)
	self.m_page = 1
	self.m_playerBtn:setEnabled(false)
	self.m_allianceBtn:setEnabled(true)
	self:generateTabView()
end

function SearchView:onClickAllianceBtn(pSender, pCCControlEvent)
	self.m_page = 2
	self.m_playerBtn:setEnabled(true)
	self.m_allianceBtn:setEnabled(false)
	self:generateTabView()
end

function SearchView:onClickSearchBtn(pSender, pCCControlEvent)
	local name = self.m_editBox:getText()
	if(tonumber(self.m_page) == 1) then
		if(#name < 3) then
			self.m_playerData = {}
			self.m_totalPlayerNum = 0
			self.m_lastPlayerSearch = name
			self:generateTabView()
			YesNoDialog:call("showYesDialog", _lang_1("113909", "3"))
		end
		if(self.m_lastPlayerSearch == name) then
			self:generateTabView()
			return
		end
		self.m_playerData = {}
		self.m_totalPlayerNum = 0
		self:addLoadingAni()
		if(self.m_waitInterface ~= nil) then
			self.m_waitInterface:call("remove")
			self.m_waitInterface = nil
		end
		self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_searchBtn)
--		self:getPlayerData(pObj)
		local function getPlayerDataCallBack(param)
			self:getPlayerData(param)
    	end
		local cmd = SearchPlayerCommand.create(name, 1, getPlayerDataCallBack)
		cmd:send()
	else
		if(#name < 3) then
			self.m_allianceData:removeAllObjects()
			self.m_totalPlayerNum = 0
			self.m_lastAllianceSearch = name
			self:generateTabView()
			YesNoDialog:call("showYesDialog", _lang_1("113997", "3"))
			return
		end
		if(self.m_lastAllianceSearch==name) then
			self:generateTabView()
			return
		elseif(self.m_lastAllianceSearch == nil) then
			self.m_lastAllianceSearch = ""
		end
		self.m_allianceData:removeAllObjects()
		self.m_totalPlayerNum = 0
		self:addLoadingAni()
		if(self.m_waitInterface ~= nil) then
			self.m_waitInterface:call("remove")
			self.m_waitInterface = nil
		end
		local function getAllianceDataCallBack(param)
			self:getAllianceData(param)
    	end
		self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_searchBtn)
		local cmd = SearchAllianceCommand.create(name, 1, getAllianceDataCallBack)
		cmd:send()
	end
end

function SearchView:addLoadingAni()
	if(self.m_loadingIcon) then
		self.m_listNode:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
	self.m_tableView:setTouchEnabled(false)
	self.m_loadingIcon = CCLoadSprite:createSprite("loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	local cSize = self.m_listNode:getContentSize();
	self.m_loadingIcon:setPosition(ccp(cSize.width/2, cSize.height/2))
	local rotateto1 = cc.RotateTo:create(0.5, 729)
	local rotateAction = cc.Sequence:create(rotateto1, nil)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.m_listNode:addChild(self.m_loadingIcon, 1000000)
end

function SearchView:removeLoadingAni()
	if(self.m_loadingIcon) then
		self.m_listNode:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
	if(self.m_tableView) then
		self.m_tableView:setTouchEnabled(true)
	end
end

function SearchView:getPlayerData(param)
	if(self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self:removeLoadingAni()
	local dict = param
	if(dict == nil) then
		return
	end
	if (dict.errorCode) then
        local code =  dict.errorCode
        CCCommonUtilsForLua:flyHint("", "", _lang(code))
        self:generateTabView()
        return
    end
     
    if(dict.page == nil) then
    	self:generateTabView()
    	return
    end
    local page = dict.page
    if(page - 1 == 0) then
    	self.m_playerData = {};
    	self.m_lastPlayerSearch = dict.key
    	self.m_totalPlayerNum = tonumber(dict.total)
    	if(self.m_totalPlayerNum == 0) then
    		self:generateTabView()
    		return
    	end
    	local list = dict.list
    	for i, v in pairs(list) do
    		local item = v
    		package.loaded["game.setting.PlayerSearchInfo"] = nil
    		 table.insert(self.m_playerData,require("game.setting.PlayerSearchInfo").new(item))
    	end
    	if(#list - self.m_totalPlayerNum < 0) then
    		self.m_playerNumPerPage = #list
    	end
    	if(dict.max) then
    		self.m_maxPlayerNum = tonumber(dict.max)
    	end
    	self:generateTabView()
    else
    	local list = dict.list
    	if(list) then
    		for i, v in pairs(list)  do
    			local item = v
    			package.loaded["game.setting.PlayerSearchInfo"] = nil 
    			table.insert(self.m_playerData, require("game.setting.PlayerSearchInfo").new(item))
    		end
    	end
    	self:generateTabView()
    end
end

function SearchView:getAllianceData(param)
	if(self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self:removeLoadingAni()
	local dict = param
	if (dict.errorCode) then
	    local code =  dict.errorCode
	    CCCommonUtilsForLua:flyHint("", "", _lang(code))
	    self:generateTabView()
	    return
	end
	local page = tonumber(dict.page)
    if(page == 1) then
    	self.m_allianceData:removeAllObjects()
    	self.m_lastAllianceSearch = dict.key
    	self.m_totalPlayerNum = tonumber(dict.total)
    	if(self.m_totalPlayerNum == 0) then
    		self:generateTabView()
    		return
    	end
    	local list = dict.list
    	for i, v in pairs(list) do
    		local item = luaToDict(v)
    		local allianceInfo = AllianceInfo:call("create")
    		allianceInfo:call("updateAllianceInfo",item)
    		self.m_allianceData:addObject(tolua.cast(allianceInfo, "cc.Ref"))
    	end
    	if(#list < self.m_totalPlayerNum) then
    		self.m_playerNumPerPage = #list
    	end
    	if(dict.max) then
    		self.m_maxPlayerNum = tonumber(dict.max)
    	end
    	self:generateTabView()
    else
    	local list = dict.list
    	if(list) then
    		for i, v in pairs(list) do
    			local item = luaToDict(v)
    			local allianceInfo = AllianceInfo:call("create")
    			allianceInfo:call("updateAllianceInfo",item)
    			self.m_allianceData:addObject(tolua.cast(allianceInfo, "cc.Ref"))
    		end
    	end
    	self:generateTabView()
    end
end

function SearchView:onTouchBegan(pTouch, pEvent)
	return true
end

function SearchView:onTouchMoved(pTouch, pEvent)
end

function SearchView:onTouchEnded(x, y)
	if(self.m_page == 1) then
		if(self.m_tableView == nil) then
			return
		end
		if(self.m_tableView:getContentOffset().y > 30 and #self.m_playerData ~= 0 and #self.m_playerData < self.m_totalPlayerNum and self.m_playerNumPerPage ~= nil and #self.m_playerData < self.m_maxPlayerNum) then
			self:addLoadingAni()
			if(self.m_waitInterface ~= nil) then
				self.m_waitInterface:call("remove")
				self.m_waitInterface = nil
			end
			self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_searchBtn)
			--self.m_tableView:setBounceable(false)
			--this->scheduleOnce(schedule_selector(SearchView::callMore), 0.0);
			self:callMore()
		end
	else 
		if(self.m_tableView:getContentOffset().y > 30 and self.m_allianceData:count() and self.m_allianceData:count() < self.m_totalPlayerNum and self.m_playerNumPerPage and self.m_allianceData:count() < self.m_maxPlayerNum) then
			self:addLoadingAni()
			if(self.m_waitInterface ~= nil) then
				self.m_waitInterface:call("remove")
				self.m_waitInterface = nil
			end
			self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_searchBtn)
			--self.m_tableView:setBounceable(false)
			--this->scheduleOnce(schedule_selector(SearchView::callMore), 0.0);
			self:callMore()
		end
	end
end

function SearchView:callMore(t)
	--self.m_tableView:setBounceable(true)
	if(self.m_page == 1) then
		local function getPlayerDataCallBack(param)
			self:getPlayerData(param)
    	end
		local nextPage = table.getn(self.m_playerData) / self.m_playerNumPerPage + 1;
		local cmd = SearchPlayerCommand.create(self.m_lastPlayerSearch, nextPage, getPlayerDataCallBack)
		cmd:send()
	else
		local function getAllianceDataCallBack(param)
			self:getAllianceData(param)
    	end
		local nextPage = self.m_allianceData:count() / self.m_playerNumPerPage + 1;
		local cmd = SearchAllianceCommand.create(self.m_lastAllianceSearch, nextPage,getAllianceDataCallBack)
		cmd:send()
	end
end

function SearchView:gridTouched(table, cell)
	
end

function SearchView:gridSizeForTable(table)
	if(self.m_page == 1) then
		if(CCCommonUtilsForLua:isIosAndroidPad()) then
			return 320*2, 220*2
		end
		return 320, 220
	else
		if(CCCommonUtilsForLua:isIosAndroidPad()) then
			return 640*2, 220*2
		end
		return 640, 220
	end
end

function SearchView:gridAtIndex(table, idx)
	if(self.m_page == 1) then
		if(#self.m_playerData == 0) then
			if(string.len(self.m_lastPlayerSearch) >= 3) then
				if(idx == 0) then
					local cell = table:dequeueGrid()
					if(cell) then
						cell:setData(nil, nil, self.m_listNode, 4, 1)
					else
						cell = SearchCell:create(nil, nil, self.m_listNode, 4, 1)
					end
					return cell
				else
					return nil
				end
			else
				if(idx == 0) then
					local cell = table:dequeueGrid()
					if(cell) then
						cell:setData(nil, nil, self.m_listNode, 5, 1)
					else
						cell = SearchCell:create(nil, nil, self.m_listNode, 5, 1)
					end
					return cell
				else
					return nil
				end
			end
		end
	
		if(idx < #self.m_playerData) then
			local cell = table:dequeueGrid()
			local tableIdx = idx + 1
			local info = self.m_playerData[tableIdx]
			for i, v in pairs(self.m_playerData)  do
    		end

			if(cell) then
				cell:setData(info, nil, self.m_listNode, 0, 1)
			else
				cell = SearchCell:create(info, nil, self.m_listNode, 0, 1)
			end
			return cell
		elseif (idx == #self.m_playerData) then
			if(#self.m_playerData % 2 == 0) then
				local cell = table:dequeueGrid()
				local t = 0
				if(#self.m_playerData < self.m_totalPlayerNum and #self.m_playerData < self.m_maxPlayerNum) then
					t = 1
				elseif(#self.m_playerData == self.m_totalPlayerNum) then
					t = 3
				elseif(#self.m_playerData == self.m_maxPlayerNum) then
					t = 2
				end
				if(cell) then
					cell:setData(nil, nil, self.m_listNode, t, 1)
				else
					cell = SearchCell:create(nil, nil, self.m_listNode, t, 1)
				end
				return cell
			else
				return nil
			end
		else
			if(#self.m_playerData % 2 == 0) then
				return nil
			else
				if(idx == #self.m_playerData  + 1) then
					local t = 0
					if(#self.m_playerData < self.m_totalPlayerNum and #self.m_playerData < self.m_maxPlayerNum) then
						t = 1
					elseif(#self.m_playerData == self.m_totalPlayerNum) then
						t = 3
					elseif(#self.m_playerData == self.m_maxPlayerNum) then
						t = 2
					end
					local cell = table:dequeueGrid()
					if(cell) then
						cell:setData(nil, nil, self.m_listNode, t, 1)
					else
						cell = SearchCell:create(nil, nil, self.m_listNode, t, 1)
					end
					return cell
				else
					return nil
				end
			end

		end
	else
		if(self.m_allianceData:count() == 0) then
			if(self.m_lastAllianceSearch == nil) then
				self.m_lastAllianceSearch = ""
			end
			if(#self.m_lastAllianceSearch >= 3) then
				if(idx == 0) then
					local cell = table:dequeueGrid()
					if(cell) then
						cell:setData(nil, nil, self.m_listNode, 4 ,2)
					else
						cell = SearchCell:create(nil, nil, self.m_listNode, 4, 2)
					end
					return cell
				else
					return nil
				end
			else
				if(idx == 0) then
					local cell = table:dequeueGrid()
					if(cell) then
						cell:setData(nil, nil, self.m_listNode, 5 ,2)
					else
						cell = SearchCell:create(nil, nil, self.m_listNode, 5, 2)
					end
					return cell
				else
					return nil
				end
			end
		end

		if(idx < self.m_allianceData:count()) then
			local info = self.m_allianceData:objectAtIndex(idx)
			local cell = table:dequeueGrid()
			if(cell) then
				cell:setData(nil, info, self.m_listNode, 0 ,2)
			else
				cell = SearchCell:create(nil, info, self.m_listNode, 0, 2)
			end
			return cell
		elseif(idx == self.m_allianceData:count()) then
			local cell = table:dequeueGrid()
			local t = 0
			if(self.m_allianceData:count() < self.m_totalPlayerNum and self.m_allianceData:count() < self.m_maxAllianceNum) then
				t = 1
			elseif(self.m_allianceData:count() == self.m_totalPlayerNum) then
				t = 3
			elseif(self.m_allianceData:count() == self.m_maxAllianceNum) then
				t = 2
			end
			if(cell) then
				cell:setData(nil, nil, self.m_listNode, t, 2)
			else
				cell = SearchCell:create(nil, nil, self.m_listNode, t, 2)
			end
			return cell
		else
			return nil
		end
	end
end

function SearchView:numberOfCellsInTableView(table)
	if(tonumber(self.m_page) == 1) then
		return math.ceil(#self.m_playerData / 2.0) + 1
	else
		return self.m_allianceData:count() + 1
	end
end

function SearchView:numberOfGridsInCell( multiTable )
	if(self.m_page == 1) then
		return 2
	else
		return 1
	end
end

function SearchCell:create(playerInfo, allianceInfo, containerNode, tipType, showType)
	local ret = SearchCell.new();
	if(ret:initView(playerInfo, allianceInfo, containerNode, tipType, showType)) then
		return ret
	end
	return nil
end

function SearchCell:initView(playerInfo, allianceInfo, containerNode, tipType, showType)
	local tmpCCB = CCBLoadFile("SearchCell_lua.ccbi", self) 
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	tmpCCB:registerScriptHandler(onNodeEvent)
  	self:addChild(tmpCCB)
	if(CCCommonUtilsForLua:isIosAndroidPad()) then
		self:setScale(2.0)
	end
	self:setData(playerInfo, allianceInfo, containerNode, tipType, showType)
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			--self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	return true
end

function SearchCell:setData(playerInfo, allianceInfo, containerNode, tipType, showType)
	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	CCLoadSprite:call("doResourceByCommonIndex", 205, true)
	CCLoadSprite:call("doResourceByCommonIndex", 307, true)
	self.m_playerInfo = playerInfo
	self.m_allianceInfo = allianceInfo
	self.m_containerNode = containerNode
	self.m_tipType = tipType
	self.m_showType = showType

	self.m_playerNode:setVisible(false)
	self.m_allianceNode:setVisible(false)
	self.m_tipLabel:setString("")
	self.m_playerIconNode:removeAllChildren()
	self.m_allianceIconNode:removeAllChildren()

	if(showType == 1) then
		if(self.m_tipType == 1) then
			self.m_tipLabel:setString(_lang("115189"))
		elseif(self.m_tipType == 2) then
			self.m_tipLabel:setString(_lang("113911"))
		elseif(self.m_tipType == 3) then
			self.m_tipLabel:setString(_lang("113912"))
		elseif(self.m_tipType == 4) then
			self.m_tipLabel:setString(_lang("113910"))
		elseif(self.m_tipType == 5) then
			self.m_tipLabel:setString(_lang_1("113909", "3"))
		end
	else
		if(self.m_tipType == 1) then
			self.m_tipLabel:setString(_lang("115189"))
		elseif(self.m_tipType == 2) then
			self.m_tipLabel:setString(_lang("113999"))
		elseif(self.m_tipType == 3) then
			self.m_tipLabel:setString(_lang("113912"))
		elseif(self.m_tipType == 4) then
			self.m_tipLabel:setString(_lang("113998"))
		elseif(self.m_tipType == 5) then
			self.m_tipLabel:setString(_lang_1("113997", "3"))
		end
	end
	if(tonumber(self.m_showType) == 1) then
		if(self.m_playerInfo == nil) then
			self.m_playerNode:setVisible(false)
			return
		end
		self.m_playerNode:setVisible(true)
		local str = self.m_playerInfo.pic
		-- if GeneralManager:call("isSpeIcon", str) then
		-- 	str = nil;
		-- 	str = str .. "g044_middle.png"
		-- else
		-- 	str = str .. "_middle.png"
		-- end

		str = CCCommonUtilsForLua:call("getGeneralMiddleIcon", str)

		local spr = CCLoadSprite:createSprite(str)

		spr:setScale(0.8)
		self.m_playerIconNode:addChild(spr, 0, 444)
		self.m_playerNameLabel:setString(self.m_playerInfo.name)
		self.m_myAlliLabel:setString(_lang("108102"))
		if(self.m_playerInfo.abbr ~= "") then
			self.m_myAlliLabel:setString(self.m_playerInfo.abbr)
		else
			self.m_myAlliLabel:setString(_lang("108714"))
		end
		local spt = CCLoadSprite:call("getSF", "Alliance_Flag_01.png")
		self.m_flagBg:initWithSpriteFrame(spt)
		if(self.m_playerInfo.serverId - 0 >= 0) then
			self.m_kingdomLabel:setString(_lang("108755") .. CC_ITOA(self.m_playerInfo.serverId))
		else
			self.m_kingdomLabel:setString(_lang("108755"))
		end
	elseif(tonumber(self.m_showType) == 2) then
		if(self.m_allianceInfo == nil) then
			self.m_allianceNode:setVisible(false)
			return
		end
		self.m_allianceNode:setVisible(true)
		local str = "("
		str = str .. self.m_allianceInfo:getProperty("shortName")
		str = str .. ") "
		str = str .. self.m_allianceInfo:getProperty("name")
		self.m_alliNameLabel:setString(str)
		self.m_leaderLabel:setString(_lang_1("115015", self.m_allianceInfo:getProperty("leader")))
		self.m_numLabel:setString(self.m_allianceInfo:getProperty("currentNum") .."/".. self.m_allianceInfo:getProperty("maxNum"))
		self.m_forceLabel:setString(self.m_allianceInfo:getProperty("totalForce"))
		self.m_allianceIconNode:removeAllChildren()
		local flag = AllianceFlagPar:call("create",self.m_allianceInfo:call("getAllianceIcon"))
		flag = tolua.cast(flag, "cc.Node")
		self.m_allianceIconNode:addChild(flag, 0, 444)

		self.m_alliLanLabel:setString(_lang(self.m_allianceInfo:getProperty("language")))
	end
end

function SearchCell:onEnter()
	--cc.Node:onEnter()
	--self:setTouchEnabled(true)
	-- body
end

function SearchCell:onExit()
	--self:setTouchEnabled(false)
	--cc.Node:onExit()
	-- body
end

function SearchCell:onTouchBegan( x, y )
	self.m_startY = y
	self.m_startX = x
	if(tonumber(self.m_showType) == 1) then
		if(self.m_playerInfo == nil) then
			return false
		end
		if((isTouchInside(self.m_clickNode1, x, y) or isTouchInside(self.m_clickNode2, x , y)) and isTouchInside(self.m_containerNode, x, y)) then
			if(self.m_tipType == 0) then
				self.m_flagBg:setColor(ccc3(128, 128, 128))
				local playerIconNode = self.m_playerIconNode:getChildByTag(444)
				playerIconNode:setColor(ccc3(128,128,128));
			end
			return true
		end
		return false
	else
		if(self.m_allianceInfo == nil) then
			return false
		end
		if(isTouchInside(self.m_clickNode, x,y) and isTouchInside(self.m_containerNode, x,y)) then
			if(self.m_tipType == 0) then
				self.m_bg:setColor(ccc3(128,128,128))
				local playerIconNode = self.m_allianceIconNode:getChildByTag(444)
				playerIconNode:setColor(ccc3(128,128,128));
			end
			return true
		end
		return false
	end
	-- body
end

function SearchCell:onTouchEnded( x, y )
	if(tonumber(self.m_showType) == 1) then
		if(self.m_playerInfo ~= nil) then
			self.m_flagBg:setColor(ccc3(255, 255, 255))
			local playerIconNode = self.m_playerIconNode:getChildByTag(444)
			playerIconNode:setColor(ccc3(255,255,255));
		else
			return
		end
		if((isTouchInside(self.m_clickNode1, x,y) or isTouchInside(self.m_clickNode2, x,y)) and isTouchInside(self.m_containerNode, x,y)) then
			local dx = x - self.m_startX;
			local dy = y - self.m_startY;
			if(math.abs(dx) > 10 or math.abs(dy) > 10) then
				return
			end
			SoundController:call("sharedSound"):call("playEffects",Music_Sfx_click_button)
			PopupViewController:call("getInstance"):call("addPopupView", SearchPlayerInfoBtnView:create(self.m_playerInfo))
		end
	else
		if(self.m_allianceInfo ~= nil) then
			self.m_bg:setColor(ccc3(255,255,255))
			local playerIconNode = self.m_allianceIconNode:getChildByTag(444)
			playerIconNode:setColor(ccc3(255,255,255));
		else
			return
		end
		if(isTouchInside(self.m_clickNode, x, y) and isTouchInside(self.m_containerNode, x, y)) then
			local dx = x - self.m_startX;
			local dy = y - self.m_startY;
			if(math.abs(dx) > 10 or math.abs(dy) > 10) then
				return
			end
			SoundController:call("sharedSound"):call("playEffects",Music_Sfx_click_button)
			PopupViewController:call("getInstance"):call("addPopupInView", SearchAllianceInfoView:create(self.m_allianceInfo))
		end
	end
	-- body
end

function SearchCell:onResolveCCBCCControlSelector(pTarget, pSelectorName )
	return nil
	-- body
end

function SearchPlayerInfoBtnView:create( info )
	local ret = SearchPlayerInfoBtnView.new()
	if(ret:initView(info)) then
		return ret
	end
	-- body
end

function SearchPlayerInfoBtnView:initView( info )
	if(self:init(true,0) == nil) then
		return false
	end
	self:setIsHDPanel(true)
	local tmpCCB = CCBLoadFile("SearchPlayerInfoBtnView_lua.ccbi", self)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	tmpCCB:registerScriptHandler(onNodeEvent)
  	self:addChild(tmpCCB)
	self:setContentSize(cc.Director:sharedDirector():getIFWinSize())
	self.m_info = info
	CCCommonUtilsForLua:setButtonTitle(self.m_viewBtn, _lang("105309"))
	CCCommonUtilsForLua:setButtonTitle(self.m_mailBtn, _lang("105308"))
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	return true
	-- body
end

function SearchPlayerInfoBtnView:onClickViewBtn(pSender, pCCControlEvent )
	local uid = self.m_info.uid
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(uid), "uid")
    LuaController:call("openPopViewInLua", dict)
	PopupViewController:call("getInstance"):call("removePopupView", self)
	-- body
end

function SearchPlayerInfoBtnView:onClickMailBtn( pSender, pCCControlEvent )
	local name = self.m_info.name
	local uid = self.m_info.uid

	MailController:call("getInstance"):call("openMailDialogViewFirst", name, uid)
	PopupViewController:call("getInstance"):call("removePopupView", self)
	-- body
end

function SearchPlayerInfoBtnView:onEnter()
	--self:setTouchMode(Touch:DispatchMode:ONE_BY_ONE)
	--self:setTouchEnabled(true)
	-- body
end

function SearchPlayerInfoBtnView:onExit(  )
	--self:setTouchEnabled(false)
	-- body
end

function SearchPlayerInfoBtnView:onTouchBegan( x, y )
	if(isTouchInside(self.m_bg, x,y)) then
		return false
	end
	return true
	-- body
end

function SearchPlayerInfoBtnView:onTouchEnded( x, y)
	if(isTouchInside(self.m_bg, x,y)) then
		return
	end
	PopupViewController:call("getInstance"):call("removePopupView", self)
end

function SearchAllianceInfoView:create( info )
	local ret = SearchAllianceInfoView.new()
	if(ret:initView(info)) then
		return ret
	end
end

function SearchAllianceInfoView:initView( info )
	if(self:init(true, 0) == false) then
		return false
	end
	self:setIsHDPanel(true)
	CCLoadSprite:doResourceByCommonIndex(205, true)
	CCLoadSprite:doResourceByCommonIndex(7, true)

	local tbg = CCLoadSprite:loadResource("technology_09.png")
	local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture())
	local maxHeight = cc.Director:sharedDirector():getIFWinSize().height
	local curHeight = -500
	while(curHeight < maxHeight) do
		local bg = CCLoadSprite:createSprite("technology_09.png")
		bg:setAnchorPoint(ccp(0, 1))
		bg:setPosition(ccp(0, curHeight))
		curHeight = curHeight + bg:getContentSize().height
		tBatchNode:addChild(bg)
	end
	if(CCCommonUtilsForLua:isIosAndroidPad()) then
		tBatchNode:setScaleX(2.4)
	end
	self:addChild(tBatchNode)
	local tmpCCB = CCBLoadFile("SearchAllianceInfoView_lua.ccbi", self)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	tmpCCB:registerScriptHandler(onNodeEvent)
  	self:addChild(tmpCCB)
	self:setContentSize(tmpCCB:getContentSize())
	local preH = self.m_viewBg:getContentSize().height
	self:changeBGHeight(self.m_viewBg)
	local newH = self.m_viewBg:getContentSize().height
	local addH = newH - preH
	if(CCCommonUtilsForLua:isIosAndroidPad()) then
		addH = cc.Director:sharedDirector():getIFWinSize().height - 2048
		addH = addH / 2.4
	end
	self.m_bottomNode:setVisible(false)
	self.m_viewBg:setVisible(false)
	if(GlobalData:call("shared"):getProperty("playerInfo"):call("isInAlliance") == false) then
		addH = 0 + addH
		self.m_bottomNode:setVisible(true)
	else
		addH = 100 + addH
	end
	self.m_funList:setContentSize(CCSize(self.m_funList:getContentSize().width, self.m_funList:getContentSize().height + addH))
	self.m_funList:setPositionY(self.m_funList:getPositionY() - addH)

	self.m_info = info

	if(self.m_info ~= nil) then
		local str = "("
		str = str .. self.m_info:getProperty("shortName")
		str = str .. ") "
		str = str .. self.m_info:getProperty("name")
		self.m_nameTxt:setString(str)
		if(GlobalData:call("shared"):getProperty("playerInfo"):call("isInAlliance") and self.m_info:getProperty("uid") == GlobalData:call("shared"):getProperty("playerInfo"):getProperty("allianceInfo"):getProperty("uid")) then
			str = _lang_2("115016", CC_ITOA(self.m_info:getProperty("currentNum")), CC_ITOA(self.m_info:call("getSelfAllianceNum")))
		else
			str = _lang_2("115016", CC_ITOA(self.m_info:getProperty("currentNum")), CC_ITOA(self.m_info:getProperty("maxNum")))
		end
		self.m_membersTxt:setString(str)
		str = _lang_1("115015", self.m_info:getProperty("leader"))
		self.m_leaderTxt:setString(str)
		str = _lang_1("115017", self.m_info:getProperty("totalForce"))
		self.m_powerTxt:setString(str)
	end

	self.m_allianceIcon:removeAllChildren()
	self.m_applyBtn:setVisible(false)
	self.m_joinAlliance:setVisible(false)
	self.m_rovkeBtn:setVisible(false)

	self:addBtnPar(self.m_joinAlliance)
	self:addBtnPar(self.m_applyBtn)
	self.m_bottomNode:setVisible(false)
	self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - addH)

	CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("115019"))
	CCCommonUtilsForLua:setButtonTitle(self.m_joinAlliance, getLang("115020"))
	CCCommonUtilsForLua:setButtonTitle(self.m_rovkeBtn, getLang("115021"))

	local flag = AllianceFlagPar:call("create",self.m_info:call("getAllianceIcon"))
	self.m_allianceIcon:addChild(flag)

	self.m_scrollView = CCScrollView:create(self.m_funList:getContentSize())
	self.m_scrollView:setDirection(kCCScrollViewDirectionVertical)
	--self.m_scrollView:setTouchPriority(Touch_Popup)
	self.m_funList:addChild(self.m_scrollView, 10000)

	local size = self.m_funList:getContentSize()
	self.m_textNode:setPositionY(0)
	self.m_textNode:removeFromParent()
	self.m_scrollView:addChild(self.m_textNode)
	self.m_scrollView:setContentSize(CCSize(self.m_funList:getContentSize().width, 60))
	self.m_scrollView:setContentOffset(ccp(0, self.m_funList:getContentSize().height - 60))
	require "game.particle.ParticleFireAni"
	local par = ParticleFireAni:create()
	self.m_fireNode1:addChild(par)
	local par2 = ParticleFireAni:create()
	self.m_fireNode2:addChild(par2)

	if(GlobalData:call("shared"):getProperty("playerInfo"):call("isInAlliance") == false) then
		self.m_bottomNode:setVisible(true)
		if(self.m_info:getProperty("isApplied")) then
			self.m_rovkeBtn:setVisible(true)
		elseif(self.m_info:getProperty("recruit") == 1) then
			self.m_joinAlliance:setVisible(true)
		else
			self.m_applyBtn:setVisible(true)
		end
	end

	if(GlobalData:call("shared"):getProperty("playerInfo"):call("isInSelfServer") == false) then
		self.m_joinAlliance:setVisible(false)
	end
	local playerServer = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
	local allianceServer = self.m_info:getProperty("serverId")
	if(playerServer ~= allianceServer) then
		self.m_rovkeBtn:setVisible(false)
		self.m_joinAlliance:setVisible(false)
		self.m_applyBtn:setVisible(false)
		self.m_bottomNode:setVisible(false)
		self.m_btnMember:setEnabled(false)
	end
	local lang = nil
	if (self.m_info:getProperty("language") == "") then
		lang = "115600"
	else 
		lang = self.m_info:getProperty("language")
	end
	self.m_language:setString(_lang(lang))
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			--self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	return true
end

function SearchAllianceInfoView:initFun(  )
	local str = "("
	str = str .. self.m_info:getProperty("shortName")
	str = str .. ") "
	str = str .. self.m_info:getProperty("name")
	self.m_nameTxt:setString(str)
	str = CC_ITOA(self.m_info:getProperty("currentNum"))
	str = str .. "/"
	str = str.. CC_ITOA(self.m_info:call("getSelfAllianceNum"))
	self.m_membersTxt:setString(str)
	str = _lang_1("115015", self.m_info:getProperty("leader"))
	self.m_leaderTxt:setString(str)
	self.m_powerTxt:setString(self.m_info:getProperty("totalForce"))
	local annStr = self.m_info:getProperty("intro")
	self.m_announceTxt:setString(annStr)
	CCCommonUtilsForLua:setButtonTitle(self.m_btnMail, _lang("115026"))
	CCCommonUtilsForLua:setButtonTitle(self.m_btnMember, _lang("115027"))
	CCCommonUtilsForLua:setButtonTitle(self.m_btnComment, _lang("115929"))
    --联盟留言关闭
    local isCommentClose = CCCommonUtilsForLua:isFunOpenByKey("alliance_comment_close")
	if isCommentClose then
		self.m_btnComment:setVisible(false)
		self.m_btnMail:setPositionX(-209);
        self.m_btnMember:setPositionX(0);
	end
	-- body
end

function SearchAllianceInfoView:onEnter()
	--self.setTouchMode(cc.TOUCHES:DispatchMode:ONE_BY_ONE)
	--self:setTouchEnabled(true)

	--self:setTitleName(_lang("115025"))
	self:initFun()
	GlobalData:call("shared"):getProperty("playerInfo").isChatView = true
	-- body
end

function SearchAllianceInfoView:onExit(  )
	if(self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	--self:setTouchEnabled(false)
	--cc.Node:onExit()
	-- body
end

function SearchAllianceInfoView:onTouchBegan(pTouch, pEvent)
	return true
	-- body
end

function SearchAllianceInfoView:onTouchEnded(pTouch, pEvent)
	-- body
end

function SearchAllianceInfoView:revokeAlliacne(pSender, pCCControlEvent)
	local function CancelApplyCallBack( obj )
		self:cancelApply(obj);
	end
	package.loaded["game.command.CancelAllianceApplyCommand"] = nil
	local cmd = require("game.command.CancelAllianceApplyCommand").create(self.m_info:getProperty("uid"), CancelApplyCallBack)
	cmd:send()
	-- body
end

function SearchAllianceInfoView:applyAlliacne( pSender, pCCControlEvent )
	local function ApplySuccessCallBack( obj )
		self:success(obj);
	end
	package.loaded["game.command.ApplyAllianceCommand"] = nil
	local cmd = require("game.command.ApplyAllianceCommand").create(self.m_info:getProperty("uid"), ApplySuccessCallBack)
	cmd:send()
	self.m_applyBtn:setEnabled(false)
	-- body
end

function SearchAllianceInfoView:joinAlliacne( pSender, pCCControlEvent )
	local function JoinSuccessCallBack( obj )
		self:joinSuccess(obj);
	end
	package.loaded["game.command.ApplyAllianceCommand"] = nil
	local cmd = require("game.command.ApplyAllianceCommand").create(self.m_info:getProperty("uid"), JoinSuccessCallBack)
	cmd:send()
	self.m_joinAlliance:setEnabled(false)
	-- body
end

function SearchAllianceInfoView:success( obj )
	self.m_applyBtn:setVisible(false)
	self.m_rovkeBtn:setVisible(true)
	self.m_rovkeBtn:setEnabled(true)
	self.m_info:setProperty("isApplied",true)
	AllianceManager:call("getInstance").needRefresh = true
	-- body
end

function SearchAllianceInfoView:joinSuccess(obj)
	MyPrint("joinSuccess")
	self.m_joinAlliance:setEnabled(true)
	if(GlobalData:call("shared"):getProperty("playerInfo"):call("isInAlliance")) then
		PopupViewController:call("getInstance"):call("removeAllPopupView")
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("AllianceInfoView"), "name")
	    dict:setObject(self.m_info, "info")
	    dict:setObject(CCString:create("true"), "bRef")
	    LuaController:call("openPopViewInLua", dict) 
	end

	local dialog = "115188"
	ChatController:call("getInstance"):call("sendCountryChat", _lang("115188") .. " (" .. _lang("115181") .. ")", CHAT_ALLIANCE, 2 ,"", dialog, nil)
	-- body
end

function SearchAllianceInfoView:cancelApply( obj )
	self.m_info:setProperty("isApplied" ,false)
	self.m_rovkeBtn:setVisible(false)
	if(self.m_info:getProperty("isApplied")) then
		self.m_rovkeBtn:setVisible(true)
		self.m_rovkeBtn:setEnabled(true)
	elseif( self.m_info.recruit == 1) then
		self.m_joinAlliance:setVisible(true)
		self.m_joinAlliance:setEnabled(true)
	else
		self.m_applyBtn:setVisible(true)
		self.m_applyBtn:setEnabled(true)
	end
	AllianceManager:call("getInstance").needRefresh = true
	-- body
end

function SearchAllianceInfoView:onMailClick( pSender, pCCControlEvent )
	MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.leader, self.m_info.leaderUid)
	-- body
end

function SearchAllianceInfoView:onMemberClick( pSender, pCCControlEvent )
	local isApply = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("allianceInfo"):getProperty("uid") ~= self.m_info:getProperty("uid")
	local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
	local serverId = self.m_info:getProperty("serverId")
	if(selfServerId == serverId) then
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("AllianceInfoMembersView"), "name")
	    dict:setObject(CCString:create(self.m_info:getProperty("uid")), "allianceId")
	    dict:setObject(CCString:create(tostring(isApply)), "isApply")
	    dict:setObject(CCString:create("0"), "clickType")
	    LuaController:call("openPopViewInLua", dict)
	else
		return
	end
	-- body
end

function SearchAllianceInfoView:onCommentClick(pSender, pCCControlEvent )
	if(GlobalData:call("shared"):getProperty("playerInfo"):call("isInAlliance") and GlobalData:call("shared"):getProperty("playerInfo").m_allianceInfo:getProperty("uid") == self.m_info:getProperty("uid")) then
		PopupViewController:call("getInstance"):call("addPopupInView", ChatView:create(CHAT_COMMENT, self.m_info:getProperty("uid")), false)
	else
		local function checkCommentCallBack( obj )
			self:checkComment(obj)
		end
    	--package.loaded["game.command.AllianceCommentCheck"] = nil
		local cmd = AllianceCommentCheck.create(self.m_info:getProperty("uid"),checkCommentCallBack)
		cmd:send()
		if(self.m_waitInterface ~= nil) then
			self.m_waitInterface:call("remove")
			self.m_waitInterface = nil
		end
		self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_btnComment)
	end
	-- body
end

function SearchAllianceInfoView:checkComment( obj )
	if(self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	local dic = obj;
	local dict1 = CCDictionary:create()
	    dict1:setObject(CCString:create("ChatView"), "name")
	    dict1:setObject(CCString:create("3"), "type")
	    dict1:setObject(CCString:create(self.m_info:getProperty("uid")), "allianceId")
	    dict1:setObject(CCString:create("0"), "countryType")

	if(dic) then
		local enable = dic:valueForKey("enable"):boolValue()
		if(enable) then
			LuaController:call("openPopViewInLua", dict1)
		else
			CCCommonUtilsForLua:flyText(_lang("E100080"))
		end
	else
		LuaController:call("openPopViewInLua", dict1)
	end
	-- body
end

function SearchAllianceInfoView:addBtnPar(btn)
	local tmpStart = "ShowFire_"
	local tmpStart1 = "ShowFireUp_"
	local s9 = CCLoadSprite:call("createScale9Sprite","sel_general.png")
	
	local size = btn:getPreferredSize()
	s9:setPreferredSize(CCSize(30 + size.width, 30 + size.height))
	s9:setPosition(CCSize(size.width/2, size.height/2))
	s9:setAnchorPoint(ccp(0.05, 0.15));
	btn:addChild(s9)
	for i = 1, 5 do
		local particle = ParticleController:call("createParticle",tmpStart .. i, CCPointZero, size.width*0.3)
		particle:setPosition(ccp(size.width/2, -3))
		particle:setPosVar(ccp(size.width/2, 0))
		btn:addChild(particle)

		local particle1 = ParticleController:call("createParticle",tmpStart .. i, CCPointZero, size.width*0.3)
		particle1:setPosition(ccp(size.width/2, size.height-3))
		particle1:setPosVar(ccp(size.width/2, 0))
		btn:addChild(particle1)

		local particle2 = ParticleController:call("createParticle",tmpStart1 .. i, CCPointZero, size.height*0.3)
		particle2:setPosition(ccp(0, size.height/2))
		particle2:setPosVar(ccp(0, size.height/2))
		btn:addChild(particle2)

		local particle3 = ParticleController:call("createParticle",tmpStart1 .. i, CCPointZero, size.height*0.3)
		particle3:setPosition(ccp(size.width, size.height/2))
		particle3:setPosVar(ccp(0, size.height/2))
		btn:addChild(particle3)
	end
end

return SearchView