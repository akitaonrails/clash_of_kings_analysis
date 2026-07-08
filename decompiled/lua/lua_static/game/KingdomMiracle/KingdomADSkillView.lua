-- setup by lixiaoming

package.loaded["game.controller.LuaCommand"] = nil
local LuaCommand = require("game.controller.LuaCommand")

local uuid = ""

local dataList = {}
local localTableView = nil

local viewInstance = nil
local designScale = 1
local officer = 0
-------------------------------------------- ADSkillCell Start --------------------------------------------
local ADSkillCell = class("ADSkillCell", function()
    return CCTableViewCell:new()
end)

function ADSkillCell:create(param,updateCall)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/ADSkillCell.ccbi"
	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	self.updateCall = updateCall
	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	self:setContentSize(nodeccb:getContentSize())

	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)


	CCCommonUtilsForLua:setButtonTitle(self.m_btnDonate, getLang("190531"))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnSkillUse, getLang("190532"))
    self.m_updateId=nil
	self:refresh(param)
	self.m_resourceNode:setVisible(false)
    return self
end

function ADSkillCell:refresh(param)
	self.showAll = param.showAll
	self.key = tonumber(param.index)

	self.type = param.type
	self.skillId = param.skillid

	local arrowRota = 0
	if param.showAll == true then
		self.m_descNode:setPositionY(self.m_node2:getContentSize().height)
		arrowRota=90
	else
		self.m_descNode:setPositionY(0)
	end
	self.m_resourceNode:setVisible(param.showAll)

	if self.m_updateId ~= nil then
		self:getScheduler():unscheduleScriptEntry(self.m_updateId)
		self.m_updateId=nil
	end
	self.cdTime = 0
	self.skillState = 1

	self.m_sprArrow:setVisible(false)
	self.m_timeNode:setVisible(false)
	self.haveData = false
	if tonumber(self.type) == 1 then
		local attachment = param.attachment
	    local resourceData = attachment.resourcelist
	    if tonumber(table.getn(resourceData))>1 then
	    	self:setResourceBar(self.m_resourceNode1,resourceData[1])
	        self:setResourceBar(self.m_resourceNode2,resourceData[2])
	        self.m_sprArrow:setVisible(true)
		    self.m_sprArrow:setRotation(arrowRota)
		    self.haveData = true
	    end
	    self.skillState = tonumber(attachment.skillstate)
	    self.cdTime = tonumber(attachment.cdtime)
	    if tonumber(self.cdTime)>0 then
	    	self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:secondFrame(dt) end, 1.0, false)
	    end
	end
	self:secondFrame(0)

	local strIcon = tostring(CCCommonUtilsForLua:getPropById(self.skillId, "icon"))..".png"
	local skillIcon = CCLoadSprite:call("createSprite",strIcon)
	self.m_skillIcon:removeAllChildren()
	if skillIcon:getContentSize().width>10 then
		self.m_skillIcon:addChild(skillIcon)
		skillIcon:setAnchorPoint(0,0)
		skillIcon:setScale(self.m_skillIcon:getContentSize().width/skillIcon:getContentSize().width)
	end
	self.m_skillName:setString(getLang(tostring(CCCommonUtilsForLua:getPropById(self.skillId, "title"))))


	local desValue = tostring(CCCommonUtilsForLua:getPropById(self.skillId, "base"))
	local desRes = string.split(desValue,";")
	local desId = tostring(CCCommonUtilsForLua:getPropById(self.skillId, "description"))

	local strDes = getLang(desId)
	local length = tonumber(table.getn(desRes))
	if length == 1 then
		strDes = getLang(desId,tostring(desRes[1]))
	elseif length ==2 then
		strDes = getLang(desId,tostring(desRes[1]),tostring(desRes[2]))
	elseif length ==3 then
		strDes = getLang(desId,tostring(desRes[1]),tostring(desRes[2]),tostring(desRes[3]))
	elseif length ==4 then
		strDes = getLang(desId,tostring(desRes[1]),tostring(desRes[2]),tostring(desRes[3]),tostring(desRes[4]))
	end
	self.m_skillDesc:setString(strDes)


	local rightData = tostring(CCCommonUtilsForLua:getPropById(self.skillId, "right"))
	local useEnable = false
	if rightData=="0" or rightData=="" then
		useEnable = true
	else
		local rightRes = string.split(rightData,";")
		for i,v in ipairs(rightRes) do
			if tonumber(v)==tonumber(officer) then
				useEnable=true
				break
			end
		end
	end
	self.m_btnSkillUse:setEnabled(useEnable)



end

function ADSkillCell:secondFrame(dt)
	if tonumber(self.cdTime) <=0 then
		self.m_timeNode:setVisible(false)
		return
	end
	self.m_timeNode:setVisible(true)

	local now = LuaController:call("getTimeStamp")
    local updateTimeFormate = tonumber(self.cdTime) - now
    updateTimeFormate = math.max(updateTimeFormate,0)
    if updateTimeFormate > 0 then 
        self.m_labelTime:setString(format_time(updateTimeFormate))
        if self.skillState == 1 then
        	self.m_labelTime:setColor(cc.c3b(34, 252, 255))
        else
        	self.m_labelTime:setColor(cc.c3b(255, 0, 0))
        end
    else
    	self.m_timeNode:setVisible(false)
    	self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    	self.m_updateId=nil
    end
end

function ADSkillCell:onEnter()
end

function ADSkillCell:onExit()
	if self.m_updateId ~= nil then
		self:getScheduler():unscheduleScriptEntry(self.m_updateId)
		self.m_updateId=nil
	end
end

function ADSkillCell:setResourceBar(resourceNode,resourceData)
	local resourceMax = self:getNumberByType(tonumber(resourceData.type))
	local resourceCount = tonumber(resourceData.count)
	local strResource = tostring(resourceCount).."/"..tostring(resourceMax)
	resourceNode:getChildByTag(2):setString(strResource)
	local scale = 1
	if resourceMax > 0 then
		scale = resourceCount/resourceMax
	end
	resourceNode:getChildByTag(1):setScaleX(scale)

	resourceNode:getChildByTag(3):removeAllChildren()
    local resIcon = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getResourceIconByType", tonumber(resourceData.type)))
    resourceNode:getChildByTag(3):addChild(resIcon)
    resIcon:setPosition(resourceNode:getChildByTag(3):getContentSize().width/2,resourceNode:getChildByTag(3):getContentSize().height/2)
    resIcon:setScale(resourceNode:getChildByTag(3):getContentSize().width/resIcon:getContentSize().width)
    local costNode = self:getDonateCostNode()
    self.m_costNode:addChild(costNode)
    costNode:setPosition(-costNode:getContentSize().width/2,0)
end

function ADSkillCell:getDonateCostNode()
	local costData = CCCommonUtilsForLua:getPropById(self.skillId, "donate_once")
	local costList = string.split(costData, "|")
	local nodeWidth = 0
	local costNode = cc.Node:create()
	local iconSize = 30
	for i,v in ipairs(costList) do
		local oneRes = string.split(v,";")
		local type = tonumber(oneRes[1])

		local iconCost = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getResourceIconByType",type))
		iconCost:setAnchorPoint(0,0)
		costNode:addChild(iconCost)
		iconCost:setPosition(nodeWidth,0)
		iconCost:setScale(iconSize/iconCost:getContentSize().width)
		nodeWidth = nodeWidth+iconSize

		local labelCost = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
		labelCost:setAnchorPoint(0,0)
		local strCost = tostring(self:getResourceNumShow(tonumber(oneRes[2])))
		labelCost:setString(strCost)
		costNode:addChild(labelCost)
		labelCost:setPosition(nodeWidth,0)
		nodeWidth=nodeWidth+labelCost:getContentSize().width+5
	end
	costNode:setContentSize(nodeWidth,0)
	return costNode
	
end

function ADSkillCell:getNumberByType(resourceType)
	local costData = CCCommonUtilsForLua:getPropById(self.skillId, "cost")
	local costList = string.split(costData, "|")
	local num = 0
	for i,v in ipairs(costList) do
		local oneRes = string.split(v,";")
		if tonumber(oneRes[1])==tonumber(resourceType) then
			num=tonumber(oneRes[2])
			break
		end
	end
	return num
end

function ADSkillCell:onDonateClick()
	local function getDataCallBack(params)
		if nil ~= params:objectForKey("resource") then
    		GlobalData:call("getResourceInfo"):call("setResourceData", params:objectForKey("resource"))
    	end
		if self.updateCall then
			self.updateCall()
		end
    end
	local getCmd = LuaCommand.create("ad.donate",getDataCallBack)
	getCmd:putParam("uuid", CCString:create(uuid))
	getCmd:putParam("skillid", CCString:create(tostring(self.skillId)))
	getCmd:send()	

end

function ADSkillCell:onSkillUseClick()
	local now = LuaController:call("getTimeStamp")
    local cdTimeLeft = tonumber(self.cdTime) - now 
	if tonumber(self.skillState)==0 and cdTimeLeft>0 then
		YesNoDialog:show(getLang("190545"))
		return
	end
	local function getDataCallBack(params)
		viewInstance:reloadData()
    end
	local getCmd = LuaCommand.create("ad.skillusing",getDataCallBack)
	getCmd:putParam("uuid", CCString:create(uuid))
	getCmd:putParam("skillid", CCString:create(tostring(self.skillId)))
	getCmd:send()	
end


function ADSkillCell:getResourceNumShow(resourceNum)
	local num = tonumber(resourceNum)
	local indexCount = 1
	local showTable = {"","K","M","G","T","P","E"}
	while (num>1000)
		do
		num=num/1000
		indexCount = indexCount+1
	end
	local resShow = tostring(math.floor(num))
	if(indexCount<tonumber(table.getn(showTable))) then
		resShow = resShow..tostring(showTable[indexCount])
	end
	return resShow
end

function ADSkillCell:getResourceNumByType(type)
	local resourceNum = 0
	local resourceInfo = GlobalData:call("getResourceInfo")
	local key = ""
	if type ==21 then
		key = "sandstone"
	elseif type==22 then
		key = "carbite"
	elseif type==23 then
	    key = "marble"
	elseif type==24 then
	    key = "granite"
    elseif type==25 then
	    key = "limestone"
	end
	resourceNum = tonumber(resourceInfo:getProperty(tostring(key)))
	return resourceNum
end

-------------------------------------------- ADSkillCell End --------------------------------------------


local KingdomADSkillView = class("KingdomADSkillView",
    function()
        return PopupBaseView:create()
    end
)
KingdomADSkillView.__index = KingdomADSkillView

function KingdomADSkillView:create(param)
	local view = KingdomADSkillView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function KingdomADSkillView:initView(param)
	if self:init(true, 1) == false then
		Dprint("SacrificeView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	local winSize = cc.Director:getInstance():getIFWinSize()
	self.winSize = winSize


	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 5, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 505, true)


	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/KingdomADSkillView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if m_bIsPad then
  		designScale = 2.4
  		ccbiURL="hdccbi/KingdomADSkillView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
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
	self.m_listNode:setContentSize(self.m_listNode:getContentSize().width,self.m_listNode:getContentSize().height+addHeight)
	layer:setPositionY(-addHeight)


    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo and playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end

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
    self.m_titleTxt:setString(getLang("190515"))
	self:initTableView()
	uuid = param.uuid
	self.type = param.type

	viewInstance=self
	self.m_labelDesc:setString(getLang("190530"))

	self:reloadData()
	return true

end

function KingdomADSkillView:reloadData()
	local function getDataCallBack(params)
		local oldList = dataList
		dataList = {}
    	local dataDic = dictToLuaTable(params)
    	local skillList = dataDic.skilllist
    	for i,v in ipairs(skillList) do
    		v.index = i
    		local showAll = false
    		for k,o in ipairs(oldList) do
    			if tonumber(o.skillid)==tonumber(v.skillid) then
    				showAll = o.showAll
    			end
    		end
    		v.showAll = showAll
    		table.insert(dataList,v)
    	end
    	local oldSet = localTableView:getContentOffset()
    	localTableView:reloadData()
    	if table.getn(oldList)>0 then
    		localTableView:setContentOffset(oldSet)
    	end
    	-- 
    	
    end
	local getCmd = LuaCommand.create("ad.skillinfo",getDataCallBack)
	getCmd:putParam("uuid", CCString:create(uuid))
	getCmd:send()	
end


function KingdomADSkillView:initTableView()
	self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(KingdomADSkillView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(KingdomADSkillView.tableCellTouched,cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(KingdomADSkillView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(KingdomADSkillView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(KingdomADSkillView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:reloadData()
    localTableView=self.m_tableView
end

function KingdomADSkillView:onTouchBegan(x, y)
	return true
end

function KingdomADSkillView:onTouchMoved(x, y)
end

function KingdomADSkillView:onTouchEnded(x, y)
end

function KingdomADSkillView:onTipBtnClick()
	LuaController:call("showFAQ","45253")
end

function KingdomADSkillView.scrollViewDidScroll(view)

end

function KingdomADSkillView.tableCellTouched(tab,cell)
	if tonumber(cell.type) ~=1 or cell.haveData==false then
		return
	end
	local showAll = not cell.showAll
	dataList[cell.key].showAll=showAll
	local offSet = localTableView:getContentOffset()
    localTableView:reloadData()
    local newSet = localTableView:getContentOffset()
    if showAll == true then
    	offSet.y=offSet.y-220*designScale
    else
    	offSet.y=offSet.y+220*designScale
    end
    if offSet.y>newSet.y then
    	localTableView:setContentOffset(offSet)
    end
end

function KingdomADSkillView.cellSizeForTable(tab,idx)
	local data = dataList[idx+1]
	if data.showAll == true then
		return 640*designScale,350*designScale
	else
		return 640*designScale,130*designScale
	end
end

function KingdomADSkillView.tableCellAtIndex(tab, idx)

	local function updateCall()
		viewInstance:reloadData()
	end
	local cell = tab:dequeueCell()
	if not cell then
		local pvpCell = ADSkillCell.new()
		cell = pvpCell:create(dataList[idx+1],updateCall)
		cell:setScale(designScale)
	else
		cell:refresh(dataList[idx+1])
	end
	return cell
end

function KingdomADSkillView.numberOfCellsInTableView(tab)
  return table.getn(dataList)
end

return KingdomADSkillView