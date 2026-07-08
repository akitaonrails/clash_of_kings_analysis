 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local TFCtl = require("game.KingsJourney.KingsJourneyCtl").getInstance()

local ccud = cc.UserDefault:getInstance()

local KJRICell =   class("KJRICell",cc.Layer)

local KingsJourneyRewardInfoView = class("KingsJourneyRewardInfoView", function( )
   return PopupBaseView:create()
end)

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end

function KingsJourneyRewardInfoView:create(params)
    
	local view = KingsJourneyRewardInfoView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"KingsJourneyRewardInfoView.ccbi",0,nil,true,nil)
	if view:initNode(params) then return view end
end
 
function  KingsJourneyRewardInfoView:ctor()

end

function KingsJourneyRewardInfoView:initNode(params)

    self:registerTouch()
    
     self.ui.m_pLabelTTF3:setString(getLang("681452"))
	 self.ui.m_pLabelTTF5:setString(getLang("52665573"))

	self.infoList =  {}
	local info = {}
	info.type = 0 
	info.des1 = getLang("52665574")
    info.des2 = getLang("52665575")

	self.infoList[#self.infoList + 1] = info
	--para4="20000;2|40000;3|60000;4|80000;5"
	local str = TFCtl:getDataConfig("para4")
	
    local arr = string.split(str,"|")

	for _,value in ipairs(arr) do 
		local _arr = string.split(value,";")
		local info = {}
		info.type = 1
		info.des1 = _arr[1]
    	info.des2 = _arr[2]
        self.infoList[#self.infoList + 1] = info
	end 

	self:initableVeiw()
	return true	

end


function KingsJourneyRewardInfoView:registerTouch(  )
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
		  return self:onTouchBegan(x, y)
		  
		elseif eventType == "moved" then
		else
		   self:onTouchEnded(x, y)
		 end
	   
	 end
	 self.ui.m_pLayerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	 self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
	 self.ui.m_pLayerTouch:setTouchEnabled(true)
	 self.ui.m_pLayerTouch:setSwallowsTouches(true)
end
   
   
function KingsJourneyRewardInfoView:onTouchBegan( x,y )

	if  not  isTouchInside(self.ui.m_viewBg,x,y) then 

		return true
	end 

	return true 
end

function KingsJourneyRewardInfoView:onTouchEnded( x,y )

	if  not  isTouchInside(self.ui.m_viewBg,x,y) then 
		PopupViewController:call("removePopupView", self)
	end 
end
   

function KingsJourneyRewardInfoView:onGetReward( )

end


function KingsJourneyRewardInfoView:onEnter( )

end


function KingsJourneyRewardInfoView:onExit()
     
	
end


function KingsJourneyRewardInfoView:onCleanup()

 
end
function KingsJourneyRewardInfoView:initableVeiw(tbl)

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function KingsJourneyRewardInfoView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.infoList) then return end
    
    local luaIndex  = idx +1 
	local info  =  self.infoList[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = KJRICell:create() --默认为0
	end
	cell:updateView(info)
	return cell
end

function KingsJourneyRewardInfoView:numberOfCellsInTableView(tabView)
	return #self.infoList
end

function KingsJourneyRewardInfoView:cellSizeForTable(tabView, idx)
	return 500, 50
end
------------------------------KJRICell--------------------------------------
function KJRICell:create()
	local view = KJRICell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"KJRICell.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  KJRICell:ctor()

end

function KJRICell:initNode()

	return true 
end 

function KJRICell:updateView(info)
	
	if info.type == 0 then
		self.ui.m_pLabelPNum:setColor(cc.c3b(129,118,103))
		self.ui.m_pLabelScale:setColor(cc.c3b(129,118,103))
	else 
		self.ui.m_pLabelPNum:setColor(cc.c3b(255,255,255))
		self.ui.m_pLabelScale:setColor(cc.c3b(255,255,255))
	end 
	self.ui.m_pLabelPNum:setString(info.des1)
	self.ui.m_pLabelScale:setString(info.des2)
	--
	
end 
return KingsJourneyRewardInfoView