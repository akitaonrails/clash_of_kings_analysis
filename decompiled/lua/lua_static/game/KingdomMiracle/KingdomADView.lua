-- setup by lixiaoming

local KingdomMiracleManager = require("game.KingdomMiracle.KingdomMiracleManager")

package.loaded["game.controller.LuaCommand"] = nil
local LuaCommand = require("game.controller.LuaCommand")

local dataList = {}
local localTableView = nil
local armyMax = 0
local designScale = 1


-------------------------------------------- ADArmyCell Start --------------------------------------------
local ADArmyCell = class("ADArmyCell", function()
    return CCTableViewCell:new()
end)

function ADArmyCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/ADViewArmyCell.ccbi"
	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	self:setContentSize(nodeccb:getContentSize())
	self:refresh(param)
    return self
end

function ADArmyCell:refresh(param)

	self.m_labelKingdom:setString(getLang("190524",param.country))
	self.m_labelFighting:setString(getLang("190525",param.power))
	local count = tonumber(param.count)

	if armyMax>0 then
		local scaleX = count/armyMax
		if scaleX>1 then
			scaleX=1
		end
		self.m_armyBar:setScaleX(scaleX)
	end


	self.m_armyIcon:removeAllChildren()
	local index = tonumber(param.index)
	index = index%3+3
	local headImg = "server_"..tonumber(index)..".png"
	local headIcon = CCLoadSprite:createSprite(headImg)
	headIcon:setScale(tonumber(self.m_armyIcon:getContentSize().height-30)/tonumber(headIcon:getContentSize().height))
	headIcon:setPosition(self.m_armyIcon:getContentSize().width/2,self.m_armyIcon:getContentSize().height/2)
	self.m_armyIcon:addChild(headIcon)
	self.m_labelArmy:setString(getLang("190526",tostring(count),tostring(armyMax)))

end


-------------------------------------------- ADSkillCell End --------------------------------------------


local KingdomADView = class("KingdomADView",
    function()
        return PopupBaseView:create()
    end
)
KingdomADView.__index = KingdomADView

function KingdomADView:create(param)
	local view = KingdomADView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function KingdomADView:initView(param)
	if self:init(true, 1) == false then
    	return false
	end
	self:setHDPanelFlag(true)
	local winSize = cc.Director:getInstance():getIFWinSize()
	self.winSize = winSize
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 10, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 305, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 506, true)
	CCLoadSprite:call("loadDynamicResourceByName", "kingdomMiracle")


	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/KingdomADView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if m_bIsPad then
  		designScale = 2.4
  		ccbiURL="hdccbi/KingdomADView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		Dprint("KingdomADView loadccb error")
		return false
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
	layer:setPositionY(-addHeight)
	self.addHeight = addHeight

	self.m_btnNode:setPositionY(self.m_btnNode:getPositionY()-addHeight)
	self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width,self.m_listNode:getContentSize().height+addHeight))




	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    local backBG = CCLoadSprite:createSprite("kingdomBuilding_Bg.png")
    if backBG:getContentSize().width>10 then
    	self.m_backImg:addChild(backBG)
    	backBG:setScale(self.m_backImg:getContentSize().width/backBG:getContentSize().width)
    	backBG:setPosition(self.m_backImg:getContentSize().width/2,self.m_backImg:getContentSize().height/2)
    end

    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        -- touchif:setTouchEnabled(true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    



    self.uuid = param.uuid
    self.type = tonumber(param.type)
    self.cityIndex = tonumber(param.cityIndex)
    local state = tonumber(param.state)
    local warFighting = state == KingdomMiracleState.Defending
    self.fightTips = tostring(param.canFightMiracle)
    self.m_addArmy:setEnabled(warFighting)

    if self.type == KingdomBuildingType.KingdomAttBuilding then
    	self.m_titleTxt:setString(getLang("190500"))
    	self.m_labelName:setString(getLang("190500"))
    	self.m_labelDesc:setString(getLang("190520"))
    elseif self.type == KingdomBuildingType.KingdomDefBuilding then
    	self.m_titleTxt:setString(getLang("190501"))
    	self.m_labelName:setString(getLang("190501"))
    	self.m_labelDesc:setString(getLang("190521"))
    end

    CCCommonUtilsForLua:setButtonTitle(self.m_addArmy, getLang("190516"))
    CCCommonUtilsForLua:setButtonTitle(self.m_armyBack, getLang("190527"))

    self:initTableView()
    self.countTime = 0


    self:refreshViewData()

	return true

end


function KingdomADView:refreshViewData()
	local function getDataCallBack(params)
		if params == nil then
			return
		end
    	local dataDic = dictToLuaTable(params)
	    self:updateView(dataDic)
    end

	local getCmd = LuaCommand.create("ad.info",getDataCallBack)
	getCmd:putParam("uuid", CCString:create(self.uuid))
	getCmd:send()
end

function KingdomADView:onEnter()
	self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:secondFrame(dt) end, 1.0, false)
end

function KingdomADView:onExit()
	if self.m_updateId ~= nil then
		self:getScheduler():unscheduleScriptEntry(self.m_updateId)
		self.m_updateId=nil
	end
end

function KingdomADView:secondFrame(dt)
	if tonumber(self.countTime) <=0 then
		return
	end
	self.m_timeNode:setVisible(true)
	local now = LuaController:call("getTimeStamp")
    local updateTimeFormate = tonumber(self.countTime) - now
    updateTimeFormate = math.max(updateTimeFormate,0)
    if updateTimeFormate > 0 then 
        self.m_labelTime:setString(getLang("190523",format_time(updateTimeFormate)))
    else
    	self.m_timeNode:setVisible(false)
    	self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    	self.m_updateId=nil
    	self:refreshViewData()
    end
end


function KingdomADView:initTableView()
	self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(KingdomADView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(KingdomADView.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(KingdomADView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(KingdomADView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(KingdomADView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:reloadData()
    localTableView=self.m_tableView
end


function KingdomADView:updateView(dataDic)
	if dataDic == nil then
		return
	end
	dataList={}
	local state = dataDic.state
	local peaceState = (state == 1 or state == 5)
	self.m_nodePeace:setVisible(peaceState)
	self.m_nodeWar:setVisible(not peaceState)
	self.itemId = dataDic.itemid
	armyMax = tonumber(CCCommonUtilsForLua:getPropById(self.itemId, "building_max_troop"))
	self.m_labelOwner:setString(getLang("190519",tostring(dataDic.owner)))
	local armyList = dataDic.occupylist
	for i,v in ipairs(armyList) do
		v.index=i
		table.insert(dataList,v)
	end
	table.sort(dataList, function (a,b)
		return tonumber(a.count) > tonumber(b.count)
	end )
	localTableView:reloadData()
	self.countTime = tonumber(dataDic.time)
	local score = math.floor(tonumber(dataDic.score))
	self.m_labelScore:setString(getLang("190529",tostring(score)))
	self:secondFrame(0)
end



function KingdomADView:onTouchBegan(x, y)
	return true
end

function KingdomADView:onTouchMoved(x, y)
end

function KingdomADView:onTouchEnded(x, y)
end

function KingdomADView:onTipBtnClick()
	LuaController:call("showFAQ","45253")
end

function KingdomADView:onAddArmyClick()

	if self.fightTips~="" then
		CCCommonUtilsForLua:call("flyHint", "", "", self.fightTips)
		return
	end

	self:call("closeSelf")
	local buildingType = self.type
    YuanJunTipView:call("openYuanYunView", self.cityIndex, buildingType, 0)
    
end
function KingdomADView:onArmyBackClick()
	local worldmap = WorldMapView:call("instance")
    if worldmap == nil then
        return
    end
    self:call("closeSelf")
    local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
    if marchUuid ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchUuid), "marchId")
        worldmap:call("afterMarchCancel", dict)
    end
end



function KingdomADView.scrollViewDidScroll(view)

end

function KingdomADView.tableCellTouched(tab,cell)
end

function KingdomADView.cellSizeForTable(tab,idx)
	return 640*designScale,140*designScale
end

function KingdomADView.tableCellAtIndex(tab, idx)
	local cell = tab:dequeueCell()
	if not cell then
		local pvpCell = ADArmyCell.new()
		cell = pvpCell:create(dataList[idx+1])
		cell:setScale(designScale)
	else
		cell:refresh(dataList[idx+1])
	end
	return cell
end

function KingdomADView.numberOfCellsInTableView(tab)
  return table.getn(dataList)
end

return KingdomADView
