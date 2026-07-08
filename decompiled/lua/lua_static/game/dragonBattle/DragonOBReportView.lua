-- setup by lixiaoming

local designScale = 1

local dataList = {}
-------------------------------------------- BattlePvpCell Start --------------------------------------------
local OBReportCell = class("OBReportCell", function()
    return CCTableViewCell:new()
end)

function OBReportCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/OBReportCell.ccbi"
	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	self:setContentSize(nodeccb:getContentSize())
	self:refresh(param)
    return self
end

function OBReportCell:refresh(param)
	local strTime = CCCommonUtilsForLua:call("timeStampToDate", param.createTime/1000)
    self.m_labelTime:setString(strTime);
    local isWin = param.win=="1"
    self.m_iconWin:setVisible(isWin)
    self.m_iconLose:setVisible(not isWin)
    self.m_labelKill:setString(getLang("115341",param.sumKill,param.sumDead))
    self.id = tonumber(param.id)
	self.mailId = param.mailId

    local strTitle = tostring(param.atkAbbr)
    strTitle = strTitle..getLang("103600")
    local pointType = tonumber(param.pointType)

    if pointType == 24 then
    	strTitle = strTitle..getLang("140082")
    elseif pointType == 26 then
    	strTitle = strTitle..getLang("140083")
    elseif pointType == 28 then
    	strTitle = strTitle..getLang("140084")
    elseif pointType == 30 then
    	strTitle = strTitle..getLang("140086")
    elseif pointType == 31 then
    	strTitle = strTitle..getLang("140087")
    elseif pointType == 32 then
    	strTitle = strTitle..getLang("140085")
    elseif pointType == 33 then
    	strTitle = strTitle..getLang("140090")
    elseif pointType == 34 then
    	strTitle = strTitle..getLang("140089")
    elseif pointType == 36 then
    	strTitle = strTitle..getLang("140088")
	elseif pointType == 464 then
		local name = param.isDBTwCarriageBig == "1" and getLang("53139890") or getLang("53139889")
    	strTitle = strTitle..name
    elseif pointType == 1 then
    	strTitle = getLang("140377")
    end
    if isWin then
    	strTitle = strTitle..getLang("115236")
    else
    	strTitle = strTitle..getLang("115237")
    end
    self.m_labelTitie:setString(strTitle)
end

function OBReportCell:updateCell(param)
end


-------------------------------------------- BattlePvpCell End --------------------------------------------




local DragonOBReportView = class("DragonOBReportView",
    function()
        return PopupBaseView:create()
    end
)
DragonOBReportView.__index = DragonOBReportView

function DragonOBReportView:create(param)
	local view = DragonOBReportView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function DragonOBReportView:initView(param)
	if self:init(true, 3) == false then
		-- print("SacrificeView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	local winSize = cc.Director:getInstance():getIFWinSize()
	self.winSize = winSize

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 9, true)

	self:setTitleName(getLang("140375"))

	self.param = param

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonOBReportView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if m_bIsPad then
  		designScale = 2.4
  		ccbiURL="hdccbi/DragonOBReportView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end

  	
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end


	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	if m_bIsPad then
		self:setContentSize(winSize)
	else
		self:setContentSize(nodeccb:getContentSize())
	end
	
	local addHeight = winSize.height-self:getContentSize().height
	self.m_listNode:setContentSize(self.m_listNode:getContentSize().width,self.m_listNode:getContentSize().height+addHeight)
	self.m_backSp:setContentSize(self.m_backSp:getContentSize().width,self.m_backSp:getContentSize().height+addHeight)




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
		local isFromBuilding = false
		if nil ~= self.param and self.param.isFromBuilding == true then
			isFromBuilding = true
		end
		dataList = {}
		local tableLen = table.getn(param)
		for i=1,#param do
			if isFromBuilding == false then
				if self.param and self.param.cityType == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
					if param[i].carriageUuid == self.param.targetUuid then
						table.insert(dataList, 1, param[i])
					end
				else
					if tonumber(param[i].pointType) ~= 34 then
						table.insert(dataList, 1, param[i])
					end
				end
			else
				if self.param.cityType ~= nil 
					and param[i].pointType ~= nil
					and tonumber(param[i].pointType) == tonumber(self.param.cityType) then
					if self.param.cityType == 1 then 
						-- 玩家城堡
						if param[i].uid ~= nil 
							and self.param.playerUid ~= nil
							and self.param.playerUid == param[i].uid then
							table.insert(dataList, 1, param[i])
						end
					else
						-- 普通建筑
						if param[i].targetId ~= nil
							and self.param.index ~= nil
							and tonumber(param[i].targetId) == tonumber(self.param.index)
							then
							table.insert(dataList, 1, param[i])
						end
					end
				end
			end
		end
		self.m_tableView:reloadData()
		if table.getn(dataList) == 0 then
			local label = cc.Label:createWithSystemFont(getLang("140376"), "Helvetica", 30)
			self:addChild(label)
			label:setPosition(self:getContentSize().width/2,self:getContentSize().height/2)
			label:setScale(designScale)

		end
	end
	local getCmd = require("game.command.OBReportCommand").create(getBattleListCallBack)
	getCmd:send()

	return true

end


function DragonOBReportView:initTableView()
	self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(DragonOBReportView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(DragonOBReportView.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(DragonOBReportView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(DragonOBReportView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(DragonOBReportView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:reloadData()
end



function DragonOBReportView:onEnter()
end

function DragonOBReportView:onExit()
end

function DragonOBReportView:onTouchBegan(x, y)
	return true
end

function DragonOBReportView:onTouchMoved(x, y)
end

function DragonOBReportView:onTouchEnded(x, y)
end



function DragonOBReportView.scrollViewDidScroll(view)

end

function DragonOBReportView.tableCellTouched(tab,cell)
	local function getBattleListCallBack(param)
		MailController:call("getInstance"):call("openMailByData",param)
	end
	local getCmd = require("game.command.OBReportDetailCommand").create(getBattleListCallBack)
	getCmd:putParam("id", CCInteger:create(cell.id))
	getCmd.uid = tostring(cell.id)
	getCmd.mailId = cell.mailId
	getCmd:send()
end

function DragonOBReportView.cellSizeForTable(tab,idx)
	return 640*designScale,118*designScale
end

function DragonOBReportView.tableCellAtIndex(tab, idx)
	local cell = tab:dequeueCell()
	if not cell then
		local pvpCell = OBReportCell.new()
		cell = pvpCell:create(dataList[idx+1])
		cell:setScale(designScale)
	else
		cell:refresh(dataList[idx+1])
	end
	return cell
end

function DragonOBReportView.numberOfCellsInTableView(tab)
  return table.getn(dataList)
end


return DragonOBReportView







