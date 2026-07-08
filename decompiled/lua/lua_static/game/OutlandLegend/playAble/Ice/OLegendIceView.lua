

local OLegendIceView = class("OLegendIceView", cc.Layer)
local RecommendItemCell = class("RecommendItemCell",cc.Layer)
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_IceController =  require("game.OutlandLegend.playAble.Ice.OLegendIceController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

local ccud = cc.UserDefault:getInstance()
local myUid = PlayerInfoController:getUid()
function OLegendIceView:create()

    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Ice_face")

    local view = OLegendIceView.new()
    Drequire("game.OutlandLegend.playAble.Ice.OLegendIceView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendIceView:ctor()
    

end

--默认返回第一个
function OLegendIceView:getSectionBy(score)
    
    for  index = 1, #self.iceSectionArr do 
        local section = self.iceSectionArr[index]
        if section.min <= score and  score < section.max then 
            return index,section
        end 
    end 
    
    local section = self.iceSectionArr[1]

    return  1,section
end 
function OLegendIceView:initView()
    
    
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))
    
    self.iceConfig  =  OL_PlayAbleController:getPlayAbleModle():getOLegendIceConfig()

    local type = OL_IceController.currLevelId == self.iceConfig.startPoint  and "1" or "2" 
    self.iceSectionArr = OL_IceController:getIceModle():getOLegendIceSection()[type]
    
    self.itemArray = self.iceConfig.viewItems
    self.recommendedItems = self.iceConfig.recommendedItems

    local key  = myUid.."_".."OLegendBattleNum"
	self.preActionNum = cc.UserDefault:getInstance():getIntegerForKey(key, 1)
    
     self.currIndex =   -1 
    self.ui.m_pNodeAndroid:setVisible(isAndroid())
    
    self:initWarTableView()
     
    return true
end


function OLegendIceView:initQuickEquipment()
    
    self.quickEquipment = {}
    for index = 1, #self.recommendedItems do 
        
        local equipment = {}

        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.recommendedItems[index])
        local tbl  = {}

        equipment.itemId =  self.recommendedItems[index]
       
        if data then 
            equipment.count =  tonumber(data.info.count) 
            equipment.uuid = data.info.uuid
            tbl = {itemId = equipment.itemId,type = 9, num = data.info.count}
        else 
            equipment.count = 0
            tbl = {itemId = equipment.itemId,type = 9, num = 0}
        end 
       
         LibaoCommonFunc.createItemInfoShow(tbl,self.ui["m_pNodeIcon"..index],48, nil,nil, nil, true)

         self.ui["m_pNodeIcon"..index]:getChildByTag(GOODS_BG_TAG):setVisible(false)


         CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_pNodeIcon"..index]:getChildByTag(GOODS_ICON_TAG),  equipment.count == 0)
         
         CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_pSpritebg"..index],  equipment.count == 0)

         self.ui["m_pControlUse"..index]:setEnabled(equipment.count > 0)
  
         self.quickEquipment[#self.quickEquipment + 1] = equipment
    end 

end 

function OLegendIceView:onUseButton2()

        local  tbl =  self.quickEquipment[2]
		local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(tbl.uuid,tbl.itemId,count)
end 

function OLegendIceView:onUseButton1()

        local  tbl =  self.quickEquipment[1]
		local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(tbl.uuid,tbl.itemId,count)
end 
function OLegendIceView:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function OLegendIceView:cellSizeForTable(tab, idx)

	return 72,72
end 

function OLegendIceView:tableCellAtIndex(tab, idx)

	if idx >= #self.itemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.itemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = RecommendItemCell:create() --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function OLegendIceView:numberOfCellsInTableView()
    return #self.itemArray
end 


function OLegendIceView:onButtonInfo()
   local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52902787"),{title = getLang("681820")})
   PopupViewController:addPopupView(view)
end 

function OLegendIceView:getViewContentSize()
    return self:getContentSize()
end 

function OLegendIceView:getTemperatureMax()
    return self.iceConfig.iceFieldTemperatureMax + OL_Controller:getEffectDataById("56057930")
end 

function OLegendIceView:getTemperatureDecay()
    return  math.max(0,self.iceConfig.temperatureDecay - OL_Controller:getEffectDataById("56057929"))  
end 


function OLegendIceView:updateTemperaturePerPro()
    local  actionTemperature = self:getTemperatureDecay()

    local  tmpAction = math.max(0,OL_IceController.iceFieldTemperature - self.preActionNum * (actionTemperature))
    local  iceScale2 = math.min(1,tmpAction/self:getTemperatureMax())


    self.ui.m_actbar2:setScaleY(iceScale2)
end 

function OLegendIceView:updateTemperatureProByEffect()
    self:updateTemperaturePerPro()
    self:updateTemperaturePro()

end 
function OLegendIceView:updateTemperaturePro()

    self.ui.m_pLabelIce:setString(getLang("102173",OL_IceController.iceFieldTemperature,self:getTemperatureMax()))
    local  iceScale = math.min(1,OL_IceController.iceFieldTemperature/self:getTemperatureMax())
    self.ui.m_actbar1:setScaleY(iceScale)
    
   
end 

function OLegendIceView:updateView(tbl,isInit)
     
    self:initQuickEquipment()
 -- 
   
    self:updateTemperaturePro()

   local index ,data  = self:getSectionBy(OL_IceController.iceFieldMileage)
   local max = data.max  -  data.min 
   

    

   local iconName = index == 2 and  "yigui_jindutiao_icon_05.png" or "yigui_jindutiao_icon_04.png"
   local curr =  OL_IceController.iceFieldMileage - data.min 
   
   
   local sfIcon = CCLoadSprite:call("getSF", iconName)
   self.ui.m_pSpriteEnd:setSpriteFrame(sfIcon)

   local sf = CCLoadSprite:call("getSF", data.bg_icon..".png")
   self.ui.m_pSpritebg:setSpriteFrame(sf)
 
   self.ui.m_pLabelTTFTurn:setString(getLang(data.district_name))
   self.ui.m_pLabelAct:setString(getLang("102173",curr,max))

   if  self.currIndex ~= tonumber(index) and  tonumber(index) > 1 then 
        
        if   self.currIndex ==  -1 then 
            self.currIndex = tonumber(index)
        else 
            self.currIndex = tonumber(index)
            local num = self.iceConfig.rewardNums[self.currIndex] or 0
            LuaController:flyHint("","",getLang("52903746",getLang(data.district_name),num))
        end 
      
   end 

   local  actScale = math.min(1,curr/max)  
   
   local pox = -182.0 + 364.00 * actScale
   if pox < -182 then pox = -182 end 
   self.ui.m_pNodeLight:setPositionX(pox)
  -- self.ui.m_pNodeLight:setVisible(actScale>0)
   self.ui.m_acrBar:setScaleX(actScale)
   
   gNotifierCenter:trigger("outlandLegend_playAble_refreshView",{name = data.level_name ,image = data.banner})
   
   if self.m_tableView then 
     self.m_tableView:reloadData()
   end 

   self:refreshActionNoBattle() --只有穿脱装备才时，只检测可以行动
  
   self:updateTemperaturePerPro()
end 

function OLegendIceView:onButtonBack()
    gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = self.iceConfig.returnPoint})
end 

function OLegendIceView:refreshAction()
    
    OL_IceController.isAction  = true 
    self.ui.m_pNodeBack:setVisible(false)
    if OL_IceController.iceFieldTemperature ~= 0 then 
        gNotifierCenter:trigger("outlandLegend_playAble_update_fight_button")
        return 
    end 

    OL_IceController.isAction = false 
    gNotifierCenter:trigger("outlandLegend_playAble_update_fight_button")
    self.ui.m_pNodeBack:setVisible(true)
   
end 


function OLegendIceView:refreshActionNoBattle()
     
    if (OL_IceController.isAction == false) and (not OL_IceController.isBttle) and OL_IceController.iceFieldTemperature ~= 0 then 
        self.ui.m_pNodeBack:setVisible(false)
        OL_IceController.isAction  = true 
        gNotifierCenter:trigger("outlandLegend_playAble_update_fight_button")
    end 
end 

function OLegendIceView:refreshProByAction(tbl)
   self.preActionNum = tbl.num
   self:updateTemperaturePerPro()
end 

function OLegendIceView:fightEnd()
    self:refreshAction()
end 



function OLegendIceView:onEnter()
    
    gNotifierCenter:listen("push.outland.ice", self.updateView, self)
    gNotifierCenter:listen("OLegendBattle_ActionChange", self.refreshProByAction, self)
    gNotifierCenter:listen("outlandLegend_fightEnd", self.fightEnd, self)
   -- gNotifierCenter:listen("push.outland.effect", self.updateTemperatureProByEffect, self)
    gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
    self:updateView()
    self:refreshAction()
    
end 

function OLegendIceView:refreshItemNums(itemdId)

    for index = 1, #self.recommendedItems do 
        
       if itemdId == self.recommendedItems[index] then 

        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.recommendedItems[index])
        CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_pNodeIcon"..index]:getChildByTag(GOODS_ICON_TAG),  data == nil)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_pSpritebg"..index],  data == nil)
        self.ui["m_pControlUse"..index]:setEnabled( not (data == nil))
       
       end 
    

    end 
end 

function OLegendIceView:onExit()

     gNotifierCenter:ignore("push.outland.ice", self.updateView, self)
     gNotifierCenter:ignore("OLegendBattle_ActionChange", self.refreshProByAction, self)
     gNotifierCenter:ignore("outlandLegend_fightEnd", self.fightEnd, self)
     gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
--gNotifierCenter:ignore("push.outland.effect", self.updateTemperatureProByEffect, self)

end 

function OLegendIceView:openGhostsUpgradeView(type)

    local view =  Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView"):create({selectId = type})
	PopupViewController:addPopupView(view)

end 


---------------------RecommendItemCell-----------------------

function RecommendItemCell:create()
	  
    local view = RecommendItemCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendItemCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function RecommendItemCell:init()

	return true 
end 


function RecommendItemCell:onEnter()
    Dprint("")
    gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
end 

function RecommendItemCell:onExit()
    gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
end 

function RecommendItemCell:refreshItemNums(itemId)
  
    if  self.itemId == itemId then 
        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.itemId)
        if data then 
            self.ui.m_numLabel:setString(data.info.count)
        end 
    end 
end 

function RecommendItemCell:refreshCell(params)
   
	 self.ui.m_pNodeNum:setVisible(true)
     self.itemId = params
	
	 --m_numLabel
	 self.ui.m_picNode:removeAllChildren()
     local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.itemId)
     local tbl  = {}
     if data then 
        tbl = {itemId = data.info.itemId,type = 9, num = data.info.count}
     else 
        tbl = {itemId = self.itemId,type = 9, num = 0}
     end 
	 
     LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_picNode,94, nil,self.ui.m_numLabel, nil, true)
	 
     self:setScale(0.6)
end 


return OLegendIceView