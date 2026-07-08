-- setup by lixiaoming
local dataList = {}
-------------------------------------------- BattlePvpCell Start --------------------------------------------
local BattlePvpCell = class("BattlePvpCell", function()
    return CCTableViewCell:new()
end)

function BattlePvpCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/DragonBattlePVPCell.ccbi"
	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	self:setContentSize(nodeccb:getContentSize())
	self:refresh(param)

	registerNodeEventHandler(self)

    return self
end

function BattlePvpCell:onEnter(  )
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 1.0, false))
end

function BattlePvpCell:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function BattlePvpCell:onEnterFrame(  )
	local now = GlobalData:call("getTimeStamp")
	local fightBeginTime = self.param.fightBeginTime
	local fightEndTime = self.param.fightEndTime
	self.m_btnLiveRed:setVisible(false)
	self.m_liveTime:setVisible(false)
	self.m_iconTime:setVisible(false)
	if CCCommonUtilsForLua:call("isFunOpenByKey", "wa_ob") == false then
		return 
	end
	self.m_liveTime:setVisible(true)
	if nil ~= fightBeginTime and nil ~= fightEndTime and "" ~= fightBeginTime and "" ~= fightEndTime then
		fightBeginTime = tonumber(fightBeginTime) / 1000
		fightEndTime = tonumber(fightEndTime) / 1000
		if fightEndTime > now then
			self.m_btnLiveRed:setVisible(true)
			if fightBeginTime > now then
				self.m_iconTime:setVisible(true)
				self.m_liveTime:setString(format_time(fightBeginTime - now))
				self.m_iconTime:setPositionX(self.m_liveTime:getPositionX() - self.m_liveTime:getContentSize().width * 0.5 - self.m_iconTime:getContentSize().width * 0.5)
			else
				-- 140364=比赛中
				self.m_liveTime:setString(getLang("140364"))
			end
		else
			-- 140337=巨龙战役已结束
			self.m_liveTime:setString(getLang("140337"))
		end
	end
end


-- (long) fightBeginTime: 1488547002732
-- (long) fightEndTime: 1488554202732
function BattlePvpCell:refresh(param)
	self.param = param
	self:onEnterFrame()
	local team = param.team
	if team ~= nil then
		self.m_leftRank:setString(getLang("132484",tostring(team.rankNum)))
		self.m_leftRate:setString(getLang("132485",tostring(team.wins2)))
		self.m_leftScore:setString(getLang("132486",tostring(team.score)))
		local strAlaName = "("..tostring(team.abbr)..")"..tostring(team.name)

		if string.len(strAlaName) > 10 then
			strAlaName = CCCommonUtilsForLua:call("subStrByUtf8",strAlaName,0,10)
			strAlaName = strAlaName.."..."
		end
		self.m_leftAlaName:setString(strAlaName)

		local kingName = tostring(team.kingName)
		if string.len(kingName) > 10 then
			kingName = CCCommonUtilsForLua:call("subStrByUtf8",kingName,0,10)
			kingName = kingName.."..."
		end
		self.m_leftKingdom:setString(kingName)




		local flagScale = 1
		local flagName = tostring(team.icon)
		if flagName == "" then
			flagScale = 0.71
		end
		local flag = AllianceFlagPar:call("create",flagName..".png")
		flag = tolua.cast(flag, "cc.Node")
		flag:setScale(flagScale)
		self.m_leftFlagNode:addChild(flag)
	end

	team = param.enemy
	if team ~= nil then
		self.m_rightRank:setString(getLang("132484",tostring(team.rankNum)))
		self.m_rightRate:setString(getLang("132485",tostring(team.wins2)))
		self.m_rightScore:setString(getLang("132486",tostring(team.score)))

		local strAlaName = "("..tostring(team.abbr)..")"..tostring(team.name)
		if string.len(strAlaName) > 10 then
			strAlaName = CCCommonUtilsForLua:call("subStrByUtf8",strAlaName,0,10)
			strAlaName = strAlaName.."..."
		end
		self.m_rightAlaName:setString(strAlaName)

		local kingName = tostring(team.kingName)
		if string.len(kingName) > 10 then
			kingName = CCCommonUtilsForLua:call("subStrByUtf8",kingName,0,10)
			kingName = kingName.."..."
		end
		self.m_rightKingdom:setString(kingName)

		local flagScale = 1
		local flagName = tostring(team.icon)
		if flagName == "" then
			flagScale = 0.71
		end
		local flag = AllianceFlagPar:call("create",flagName..".png")
		flag = tolua.cast(flag, "cc.Node")
		flag:setScale(flagScale)
		self.m_rightFlagNode:addChild(flag)
	end

end

function BattlePvpCell:onLiveClickRed(  )
	MyPrint("BattlePvpCell:onLiveClickRed")
	local now = GlobalData:call("getTimeStamp")
	local fightBeginTime = self.param.fightBeginTime
	local fightEndTime = self.param.fightEndTime
	local ticketPayed = self.param.ticketPayed or "0"
	MyPrint("ticketPayed ", ticketPayed)
	ticketPayed = tonumber(ticketPayed)
	MyPrint("ticketPayed ", ticketPayed)
	if nil ~= fightBeginTime and nil ~= fightEndTime and "" ~= fightBeginTime and "" ~= fightEndTime then
		fightBeginTime = tonumber(fightBeginTime) / 1000
		fightEndTime = tonumber(fightEndTime) / 1000
		if fightBeginTime > now then
			local leftTime = fightBeginTime - now
			YesNoDialog:call("show", _lang_1("140365", format_time(leftTime)))
		elseif fightEndTime > now then
			local function sureToOB(  )
				ActivityController:call("enterDragonOb", false, self.param.team.allianceId)
			end

			if ticketPayed ~= 0 then
				sureToOB()
			else
				local itemId = 211428
	            local info = ToolController:call("getToolInfoByIdForLua", itemId)
	            if info:call("getCNT") <= 0 then
	            	-- E100165=道具数量不足
	            	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165"))
	            	return
	            end
	            YesNoDialog:call("show", _lang_2("140366", info:call("getName"), tostring(info:call("getCNT"))), cc.CallFunc:create(sureToOB))
			end
			
        end
	end
end


function BattlePvpCell:updateCell(param)
end


-------------------------------------------- BattlePvpCell End --------------------------------------------





-------------------------------------------- BattleListCommand Start --------------------------------------------
local BATTLE_LIST_COMMAND = "dragon.battle.top100"

local cmdCallBack = nil

local DragonBattleListCommand = class("DragonBattleListCommand", LuaCommandBase)
function DragonBattleListCommand.create(callBack)
	local ret = DragonBattleListCommand.new()
	cmdCallBack = callBack
	ret:initWithName(BATTLE_LIST_COMMAND)
	return ret
end


function DragonBattleListCommand:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= BATTLE_LIST_COMMAND then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = params:objectForKey("top100")
	local battleList = tolua.cast(params, "CCArray")
	local tbl = arrayToLuaTable(battleList)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	if cmdCallBack ~= nil then
		cmdCallBack(tbl)
		cmdCallBack = nil
	end
	return true
end
-------------------------------------------- BattleListCommand End --------------------------------------------









local DragonBattleListView = class("DragonBattleListView",
    function()
        return PopupBaseView:create()
    end
)
DragonBattleListView.__index = DragonBattleListView

function DragonBattleListView:create(param)
	local view = DragonBattleListView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function DragonBattleListView:initView(param)
	if self:init(true, 1) == false then
		-- print("SacrificeView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	local winSize = cc.Director:getInstance():getIFWinSize()
	self.winSize = winSize

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 205, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 516, true)


	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonBattleListView.ccbi"
	local designScale = 1
  	self.m_bIsPad = m_bIsPad
  	if m_bIsPad then
  		designScale = 2.4
  		ccbiURL="hdccbi/DragonBattleListView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- print("HeroGarrisonView loadccb error")
		return false
	end

  	
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end

	local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
	layer:setContentSize(winSize)
	self:addChild(layer)

	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	if m_bIsPad then
		self:setContentSize(winSize)
	else
		self:setContentSize(nodeccb:getContentSize())
	end
	
	local addHeight = winSize.height-self:getContentSize().height
	self.m_listNode:setContentSize(self.m_listNode:getContentSize().width,self.m_listNode:getContentSize().height+addHeight)
	layer:setPositionY(-addHeight)




	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        -- touchif:setTouchEnabled(true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.m_titleTxt:setString(getLang("132483"))
	self:initTableView()


	local function getBattleListCallBack(param)
		dump(param, "getBattleListCallBack param")
		for i,v in ipairs(param) do
			table.insert(dataList,v)
		end
		self.m_tableView:reloadData()

		if table.getn(dataList) == 0 then
			local label = cc.Label:createWithSystemFont(getLang("132493"), "Helvetica", 30)
			self:addChild(label)
			label:setPosition(self:getContentSize().width/2,self:getContentSize().height/2)

		end





	end
	local getCmd = DragonBattleListCommand.create(getBattleListCallBack)
	getCmd:send()

	return true

end


function DragonBattleListView:initTableView()
	self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(DragonBattleListView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(DragonBattleListView.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(DragonBattleListView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(DragonBattleListView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(DragonBattleListView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:reloadData()
end



function DragonBattleListView:onEnter()
end

function DragonBattleListView:onExit()
end

function DragonBattleListView:onTouchBegan(x, y)
	return true
end

function DragonBattleListView:onTouchMoved(x, y)
end

function DragonBattleListView:onTouchEnded(x, y)
end

function DragonBattleListView:onTipBtnClick()
	LuaController:call("showFAQ","45247")
end




function DragonBattleListView.scrollViewDidScroll(view)

end

function DragonBattleListView.tableCellTouched(tab,cell)
    
end

function DragonBattleListView.cellSizeForTable(tab,idx)
	return 640,175
end

function DragonBattleListView.tableCellAtIndex(tab, idx)
	local cell = tab:dequeueCell()
	if not cell then
		local pvpCell = BattlePvpCell.new()
		cell = pvpCell:create(dataList[idx+1])
	else
		cell:refresh(dataList[idx+1])
	end
	return cell
end

function DragonBattleListView.numberOfCellsInTableView(tab)
  return table.getn(dataList)
end



return DragonBattleListView







