
--目前只针对体力进行 后续可做区分
local OLegendItemUesEnergyView = class("OLegendItemUesEnergyView",PopupBaseView)


local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

local EnergyItemCell = class("EnergyItemCell",cc.Layer)

function OLegendItemUesEnergyView:create(params)
    local view = OLegendItemUesEnergyView.new()
    Drequire("game.OutlandLegend.bag.OLegendItemUesEnergyView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function OLegendItemUesEnergyView:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
end

function OLegendItemUesEnergyView:closeSchedule()
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function OLegendItemUesEnergyView:onTouchBegan( x,y )
    return true  
end 

function OLegendItemUesEnergyView:onTouchMoved(x, y)
end

function OLegendItemUesEnergyView:refreshItem(tbl)
	local arr = OLegendItemController:getInstance():getItemModle():getItemByType(OLegendItemController.BagType.PhysicalStrength)
	self.itemArray = {}
    for  _,v in pairs(arr or {}) do 
	 	table.insert(self.itemArray,v)
    end 

	if not tbl then
		self.selectId = 1
	end

	self.ui.m_pNodeDes:setVisible(#self.itemArray>0)
	self.ui.m_pLabelNothing:setVisible(#self.itemArray<=0)
	self:initWarTableView()
end

function OLegendItemUesEnergyView:initWarTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_infoNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_infoNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function OLegendItemUesEnergyView:cellSizeForTable(tab, idx)
	return 120,110
end 

function OLegendItemUesEnergyView:tableCellAtIndex(tab, idx)
	if idx >= #self.itemArray then return end
    local luaIndex  = idx +1 
	local itemData =  self.itemArray[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = EnergyItemCell:create() --默认为0
		local function setSelect(index)
            if (index) == self.selectId then
                return 
            end
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                cell:updateSelect(false) 
            end
            self.selectId = index
			self:refreshItemInfo()
        end
        cell:setSelectFun(setSelect)
	end
	cell:refreshCell(itemData,luaIndex,self.selectId)
	return cell
end 

function OLegendItemUesEnergyView:refreshItemInfo()
	local data = self.itemArray[self.selectId]
	if data then 
		self.ui.m_pLabelName:setString(getLang(data.config.name))
		self.ui.m_pLabelDes:setString(getLang(data.config.desc))
		self.ui.m_pLabelValue:setString("")
	end 
	local config = data and data.config or {}
	local canUse = OLegendItemController:getInstance():checkItemCanUse(config)
	self.ui.m_useBtn:setEnabled(canUse)
end 

function OLegendItemUesEnergyView:onButtonUes()
	local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
	local item =  self.itemArray[self.selectId]
	if  item then 
		local useTitle = getLang("104955",getLang(item.config.name))
		local view = ToolNumSelectView:create(item.config.id, tonumber(item.info.count), nil, 16 , useTitle , "250058" , nil , nil ,nil,item.info.uuid)
		PopupViewController:addPopupView(view)
	end 
end 

function OLegendItemUesEnergyView:numberOfCellsInTableView(tab)
	return  #self.itemArray
end 

function OLegendItemUesEnergyView:onTouchEnded(x, y)
	if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end
end 

function OLegendItemUesEnergyView:initView()
	self.energyData =  OL_Controller:getOutlandLegendModle():getSetings_energy()
    self:registerTouch()
	self.ui.m_pLabelTittle:setString(getLang("137565"))
    return true
end
function OLegendItemUesEnergyView:onButtonClose()
	self:call("closeSelf")
end 

function OLegendItemUesEnergyView:useToolRefresh(tbl)
	LuaController:flyHint("","",getLang("9201316"))
	OL_BattleController:requestEnergy()
	self:refreshItem(tbl)
end

function OLegendItemUesEnergyView:onEnter()
	gNotifierCenter:listen("outlandLegend_UpdateEnergy", self.requestEnergy, self)
	gNotifierCenter:listen("USE_TOOL_CALLBACK", self.useToolRefresh, self)
	self:refreshItem()
	self:requestEnergy()
	self:refreshItemInfo()
end 

function OLegendItemUesEnergyView:onExit()
	gNotifierCenter:ignore("outlandLegend_UpdateEnergy", self.requestEnergy, self)
	gNotifierCenter:ignore("USE_TOOL_CALLBACK", self.useToolRefresh, self)
	self:closeSchedule()
end

function OLegendItemUesEnergyView:requestEnergy()
	self:closeSchedule()
	self.ui.m_desValue:setString(getLang("102173",OL_BattleController.mEnergy,self.energyData.max))
	self.ui.m_res:setString(getLang("137565"))
	
    local ds = OL_BattleController:getRegainEnergyTime()
	if OL_BattleController.mEnergy < self.energyData.max and ds > 0  then 
		self.ui.m_resValue:setVisible(true)
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
    else
		self.ui.m_resValue:setVisible(false)
    end 

   local  proScale =  math.min(OL_BattleController.mEnergy/self.energyData.max,1)
   self.ui.m_valueP:setScaleX(proScale)
end 

function OLegendItemUesEnergyView:updateTime(dt)
	local ds = OL_BattleController:getRegainEnergyTime()
	if ds >= 0 then 
		self.ui.m_resValue:setString(getLang("52903587", format_time(ds)))
	else 
		self:closeSchedule()
		OL_BattleController:requestEnergy()
	end 
end 

---------------------EnergyItemCell-----------------------
function EnergyItemCell:create()
    local view = EnergyItemCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendItemCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	return nil 
end  

function EnergyItemCell:init()
	self:initTouchHandle()
	return true 
end 

function EnergyItemCell:initTouchHandle()
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end 

function EnergyItemCell:refreshCell(params,index,selectId)
	self.ui.m_pNodeNum:setVisible(true)
	self.itemData = params
	self.index = index 
	--m_numLabel
	self.ui.m_picNode:removeAllChildren()

	local tbl = {itemId = self.itemData.info.itemId,type = 47, num = self.itemData.info.count}
	LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_picNode,94, nil,self.ui.m_numLabel, nil, true)
	
	self:updateSelect(self.index == selectId)
end 

function EnergyItemCell:setSelectFun(fun)
	self.selectFun = fun
end 

function EnergyItemCell:updateSelect(isSelect)
	self.ui.m_selectSpr:setVisible(isSelect)
end 

function EnergyItemCell:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
	if isTouchInsideVis(self.ui.m_picBG,x,y) then 
		return true
	end 
    return false  
end

function EnergyItemCell:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
    end
end

function EnergyItemCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
	if self.selectFun then 
		self.selectFun(self.index)
	end 
	self:updateSelect(true)
end 

return OLegendItemUesEnergyView