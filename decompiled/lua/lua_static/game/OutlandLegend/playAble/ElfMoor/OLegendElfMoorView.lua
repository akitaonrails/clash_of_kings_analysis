--精灵去 旷野

local OLegendElfMoorView = class("OLegendElfMoorView", cc.Layer)

local HeadCell =  class("HeadCell", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendElfMoorView:create()

   CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Elf_face")
   CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendElfMoorView.new()
    Drequire("game.OutlandLegend.playAble.ElfMoor.OLegendElfMoorView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendElfMoorView:ctor()
    

end
function OLegendElfMoorView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function OLegendElfMoorView:initView()
    
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))
    self.elfMoorModle = OL_PlayAbleController:getPlayAbleModle():getOLegendElfMistConfig()
    self:initEnemyArr()
    self.mapModule = OL_MapController:getMapModule()
    -- self:initNodeEvent()
    self.ui.m_pNodeAndroid:setVisible(isAndroid())
    return true
end

function OLegendElfMoorView:initEnemyArr()
   
   self.enemyArr =  self.elfMoorModle.enemys
   
   self:initWarTableView()
   
--    if OL_BattleController.miniGameScale ~= 1 then 
--      local scale =  1/OL_BattleController.miniGameScale
--      self.ui.m_pNodeBg:setScale(scale)
--    end 
   
end 


function OLegendElfMoorView:getViewContentSize()
    return self:getContentSize()
end 

function OLegendElfMoorView:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function OLegendElfMoorView:cellSizeForTable(tab, idx)

	return 90,90
end 

function OLegendElfMoorView:tableCellAtIndex(tab, idx)

	if idx >= #self.enemyArr then return end
    
    local luaIndex  = idx +1 

	local headArray =  self.enemyArr[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = HeadCell:create() --默认为0
	end

	cell:refreshCell(headArray)

	return cell

end 

function OLegendElfMoorView:numberOfCellsInTableView()
    return #self.enemyArr
end 



function OLegendElfMoorView:updateView()
 
    if OL_BattleController:isEquipedByItem(self.elfMoorModle.gen) then 
       
        self.ui.m_pNodeEnemyInfo:setVisible(true)
    else 
        self.ui.m_pNodeEnemyInfo:setVisible(false)
    end  

    self.ui.m_pNodeItem:removeAllChildren()

    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.elfMoorModle.gen)
    local tbl  = {}
     
    local equipment = {}
    equipment.itemId = self.elfMoorModle.gen

    if data then 
        equipment.count =  tonumber(data.info.count) 
        equipment.uuid = data.info.uuid
        tbl = {itemId = equipment.itemId,type = 9, num = data.info.count}
        self.ui.m_pLabelNumIntelligence:setString(equipment.count)
    else 
        equipment.count = 0
        tbl = {itemId = equipment.itemId,type = 9, num = 0}
        self.ui.m_pLabelNumIntelligence:setString(0)
    end 
    LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeItem,64, nil,nil, nil, true)
    self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

    self:refreshGoNode()

    
end 
function OLegendElfMoorView:refreshGoNode()
    local keyData =  OLegendItemController:getInstance():getItemModle():getItemById(self.elfMoorModle.key)

    self.ui.m_pSpriteHand1:setVisible(not keyData)
    self.ui.m_pSpriteHand2:setVisible(keyData ~= nil)
    self.ui.m_pControlGo:setVisible(keyData ~= nil)
end

function OLegendElfMoorView:onButtonGo()
     
    local mapData = self.mapModule:getMapPointConfigById(self.elfMoorModle.pointId)
    local pointStr = mapData and getLang(mapData.area_name) or ""

    
    local function confirmFunc()
        
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = self.elfMoorModle.pointId})
    end

    local dialog = YesNoDialog:show(getLang("52903586",pointStr), confirmFunc)
    dialog:call("showCancelButton")

end 

function OLegendElfMoorView:onEnter()
    
      gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
      gNotifierCenter:listen("outlandLegend_updateEquipment", self.updateView, self)
      gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
      gNotifierCenter:listen("OLEGEND_BUY_SUCCESS", self.refreshGoNode, self)
      gNotifierCenter:trigger("outlandLegend_playAble_hideBg")
      self:updateView()

end 
function OLegendElfMoorView:onButtonUse()
    
    if OL_BattleController:isEquipedByItem(self.elfMoorModle.gen) then 
        return 
    end 

    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.elfMoorModle.gen)
    if data then 
        local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(data.info.uuid,data.info.itemId,count)
    end 
  
end 
function OLegendElfMoorView:onExit()

      gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
      gNotifierCenter:ignore("outlandLegend_updateEquipment", self.updateView, self)
      gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
      gNotifierCenter:ignore("OLEGEND_BUY_SUCCESS", self.refreshGoNode, self)
end 

function OLegendElfMoorView:refreshItemNums(itemId)

    if self.elfMoorModle.gen == itemId and self.elfMoorModle.gen ~=  nil then 
        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.elfMoorModle.gen)
        if data then 
            self.ui.m_pLabelNumIntelligence:setString( tonumber(data.info.count) )
        end 
    end 
  
    
end 
function OLegendElfMoorView:openGhostsUpgradeView(type)

    local view =  Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView"):create({selectId = type})
	PopupViewController:addPopupView(view)

end 

---------------------HeadCell-----------------------
function HeadCell:create()
	  
    local view = HeadCell:new()
	
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function HeadCell:init()
    self.rootNode = cc.Node:create()
    self:addChild(self.rootNode)
	return true 
end 


function HeadCell:refreshCell(params)
    self.rootNode:removeAllChildren()
    
	local ememyData = OL_BattleController:getBattleModle(): getOLBattleEnemyInfo(params.enemyId)

    local bgName  =  params.level > 0 and "jinglingqu_touxiangkuang2.png" or "jinglingqu_touxiangkuang1.png" 
    
    local bg =  CCLoadSprite:call("createSprite",bgName)
    bg:setScale(0.8)
    self.rootNode:addChild(bg)

    local icon =  CCLoadSprite:call("createSprite",ememyData.icon..".png")
    icon:setScale(0.7)

       
    local btn = cc.ControlButton:create("", "Helvetica", 18)
    local iconSize = icon:getContentSize() or cc.size(101, 101)
    btn:setPreferredSize(iconSize)
    btn:setAnchorPoint(cc.p(0.5, 0.5))
    local function onClick()
        OL_Controller:openMonsterDetailView(params.enemyId)
    end
    btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    self.rootNode:addChild(btn)
    self.rootNode:addChild(icon)
    
    self.rootNode:setPosition(ccp(45,48))
end 


return OLegendElfMoorView