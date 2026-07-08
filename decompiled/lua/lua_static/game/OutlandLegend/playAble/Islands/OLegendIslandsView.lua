-- 季风群岛
local OLegendIslandsView = class("OLegendIslandsView", cc.Layer)
local HeadCell =  class("HeadCell", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_IslandsController = require('game.OutlandLegend.playAble.Islands.OLegendIslandsController').getInstance()

function OLegendIslandsView:create()

   CCLoadSprite:call("loadDynamicResourceByName", "OLegend_MonsoonIslands_face")
   CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendIslandsView.new()
    Drequire("game.OutlandLegend.playAble.Islands.OLegendIslandsView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendIslandsView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))

    self.mapModule = OL_MapController:getMapModule()
    self.pointId = OL_IslandsController.currLevelId
    local islandConfig = OL_PlayAbleController:getPlayAbleModle():getIslandsSpearConfig()
    if self.pointId == OL_IslandsController.IslandPointId.Spear then
        islandConfig = OL_PlayAbleController:getPlayAbleModle():getIslandsSpearConfig()
        self.viewIndex = 1
    elseif self.pointId == OL_IslandsController.IslandPointId.Bow then
        islandConfig = OL_PlayAbleController:getPlayAbleModle():getIslandsBowConfig()
        self.viewIndex = 2
    elseif self.pointId == OL_IslandsController.IslandPointId.Sword then
        islandConfig = OL_PlayAbleController:getPlayAbleModle():getIslandsSwordConfig()
        self.viewIndex = 3
    end
    self.islandConfig = islandConfig
    self.oldCount = 3

    local img = CCLoadSprite:call("loadResource", "islands_bg_"..self.pointId..".png")
    self.ui.m_imgBg:setSpriteFrame(img)

    self.keyStatus = {false,false,false} -- 3个地图的初始拥有状态
    self:initSpine()
    self:initEnemyArr()
    self:updateView()
    self.ui.m_pNodeAndroid:setVisible(isAndroid())
    return true
end

function OLegendIslandsView:initEnemyArr()
   self.enemyArr =  self.islandConfig.enemys
   self:initMonsterTableView()
end 

function OLegendIslandsView:initSpine()
    local loopAnim = utils.createSpine("sk_oLegendIslands_loop","animation","sk_oLegendIslands_loop")
	if loopAnim then
		self.ui.m_mapLoopNode:addChild(loopAnim)
        self.ui.m_mapLoopNode:setVisible(false)
	end
end

function OLegendIslandsView:getViewContentSize()
    return self:getContentSize()
end 

function OLegendIslandsView:initMonsterTableView()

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

function OLegendIslandsView:cellSizeForTable(tab, idx)
	return 90,90
end 

function OLegendIslandsView:tableCellAtIndex(tab, idx)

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

function OLegendIslandsView:numberOfCellsInTableView()
    return #self.enemyArr
end 

function OLegendIslandsView:updateView()
 
    if OL_BattleController:isEquipedByItem(self.islandConfig.gen) then 
       
        self.ui.m_pNodeEnemyInfo:setVisible(true)
    else 
        self.ui.m_pNodeEnemyInfo:setVisible(false)
    end  

    self.ui.m_pNodeItem:removeAllChildren()

    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.islandConfig.gen)
    local tbl  = {}
     
    local equipment = {}
    equipment.itemId = self.islandConfig.gen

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

function OLegendIslandsView:refreshGoNode()
    local isCanGo = false
    local count = 0
    local keyArr = string.split(self.islandConfig.key,";")
    for index, value in pairs(keyArr) do
        local isHave = false
        local keyData =  OLegendItemController:getInstance():getItemModle():getItemById(value)
        if keyData and tonumber(keyData.info.count) > 0 then 
            isHave = true
            count = count + 1
        end
        self.keyStatus[index] = isHave
        self.ui["m_island_"..index]:setVisible(isHave)
    end
    
    isCanGo = count == #keyArr
    self.ui.m_islandNode:setVisible(not isCanGo)
    self.ui.m_goNode:setVisible(isCanGo)
    self.ui.m_mapOpenNode:setVisible(isCanGo)

    if self.oldCount ~= #keyArr and isCanGo then
        self:refreshOpenAnim()
    else
        self.ui.m_mapLoopNode:setVisible(isCanGo)
    end
    self.oldCount = count

    self:refreshKeyAnim()
end
-- 只有在解锁时触发一次
function OLegendIslandsView:refreshOpenAnim()
    self.ui.m_mapOpenNode:removeAllChildren()
    self.ui.m_mapOpenNode:setVisible(true)
    local openAnim = utils.createSpine("sk_oLegendIslands_open","animation","sk_oLegendIslands_open")
    if openAnim then
        self.ui.m_mapOpenNode:addChild(openAnim)
        openAnim:setAnimation(0, "animation", false)
        openAnim:registerSpineEventHandler(function(event) 
            self.ui.m_mapOpenNode:setVisible(false)
            self.ui.m_mapLoopNode:setVisible(true)
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
end

function OLegendIslandsView:refreshKeyAnim()
    self.ui["m_island_"..self.viewIndex]:setVisible(true)
    if self.keyStatus[self.viewIndex] then
        self.ui["m_island_"..self.viewIndex]:stopAllActions()
        self.ui["m_island_"..self.viewIndex]:setOpacity(255)
    else
        local function breathingEffect(image)
            local fadeIn = cc.FadeTo:create(0.5, 255)
            local fadeOut = cc.FadeTo:create(1, 0)
            local seq = cc.Sequence:create(fadeIn, fadeOut)
            local repeatForever = cc.RepeatForever:create(seq)
            image:runAction(repeatForever)
        end
        breathingEffect(self.ui["m_island_"..self.viewIndex])
    end
end

function OLegendIslandsView:onButtonGo()
    local mapData = self.mapModule:getMapPointConfigById(self.islandConfig.pointId)
    local pointStr = mapData and getLang(mapData.area_name) or ""
    
    local function confirmFunc()
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = self.islandConfig.pointId})
    end

    local dialog = YesNoDialog:show(getLang("52903586",pointStr), confirmFunc)
    dialog:call("showCancelButton")
end 

function OLegendIslandsView:onEnter()
      -- gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
      gNotifierCenter:listen("outlandLegend_updateEquipment", self.updateView, self)
      gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
      gNotifierCenter:listen("OLEGEND_BUY_SUCCESS", self.refreshGoNode, self)
      gNotifierCenter:listen("outlandLegend_close_updateInfo", self.updateView, self) -- 关闭结算界面 播放解锁效果
end 
function OLegendIslandsView:onButtonUse()
    if OL_BattleController:isEquipedByItem(self.islandConfig.gen) then 
        return 
    end 

    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.islandConfig.gen)
    if data then 
        local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(data.info.uuid,data.info.itemId,count)
    end 
  
end 
function OLegendIslandsView:onExit()
      -- gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
      gNotifierCenter:ignore("outlandLegend_updateEquipment", self.updateView, self)
      gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
      gNotifierCenter:ignore("OLEGEND_BUY_SUCCESS", self.refreshGoNode, self)
      gNotifierCenter:ignore("outlandLegend_close_updateInfo", self.updateView, self)
end 

function OLegendIslandsView:refreshItemNums(itemId)
    if self.islandConfig.gen == itemId and self.islandConfig.gen ~=  nil then 
        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.islandConfig.gen)
        if data then 
            self.ui.m_pLabelNumIntelligence:setString( tonumber(data.info.count) )
        end 
    end 
end 
function OLegendIslandsView:openGhostsUpgradeView(type)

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

return OLegendIslandsView