
--胜率评估UI

local OLegendBattleEvaluationView = class("OLegendBattleEvaluationView",PopupBaseView)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

local   BattleEvaluationCell = class("BattleEvaluationCell",cc.Layer)
local   COLUMN_MAX = 6

function OLegendBattleEvaluationView:create(params)

    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendBattleEvaluationView.new()
    Drequire("game.OutlandLegend.battle.OLegendBattleEvaluationView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendBattleEvaluationView:ctor()
  
 
end



function OLegendBattleEvaluationView:initTableView()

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

--miniMap
function OLegendBattleEvaluationView:initView(params)
    
   self.evaluationArray = {}
   self.ui.m_pLabelTittle:setString(getLang("52902700"))
   self.masterEvaluation =  OL_Controller:getOutlandLegendModle():getSetings_monsterEffectivenessLevel()
   self:registerTouch()
   self:updateEvaluationArray(params)
   self:initWarTableView()

   LuaScriptGuideController:getInstance():addUI("OldKing_Monster_Close_Btn", self.ui.m_pControlButton4)
   return true
end

function OLegendBattleEvaluationView:getEvaluationData( rate )
    rate = math.min(99,rate)
     
    if  rate < 1 and rate > 0 then 
        rate = 1 
    end 

    
    for index = 1, #self.masterEvaluation do 
        local data = self.masterEvaluation[index]
        if  data.min <= rate and rate < data.max then 
            return index,data
        end 
    end 
end 

function OLegendBattleEvaluationView:updateEvaluationArray( params )
    
    self.evaluationArray = {}
    
    local tmpArr = {}
    for index = 1, #self.masterEvaluation do 
        tmpArr[index] = {} 
        tmpArr[index].enemtyArr = {}
        tmpArr[index].evaluation = self.masterEvaluation[index] 
        tmpArr[index].index = index
    end 
  

    for _,v in pairs(params) do 
        local index,data = self:getEvaluationData(v.rate  * 100)
        table.insert(tmpArr[index].enemtyArr,v)
   end 

    for _,v in pairs(tmpArr) do 
        if  #v.enemtyArr > 0 then 
            table.insert(self.evaluationArray,v)
        end 
       
    end 

    table.sort(self.evaluationArray,function(a,b)
        return a.index > b.index
    end)
    Dprint("")
end 
function OLegendBattleEvaluationView:registerTouch(  )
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



 function OLegendBattleEvaluationView:onTouchBegan( x,y )
    --可解锁
   
    return true  
end 


function OLegendBattleEvaluationView:onTouchEnded(x, y)

	if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end

end 

function OLegendBattleEvaluationView:onTouchMoved(x, y)

end

function OLegendBattleEvaluationView:onEnter()
      
end 

function OLegendBattleEvaluationView:onExit()
 
end 

function OLegendBattleEvaluationView:onButtonClose()
    self:call("closeSelf")
end 

function OLegendBattleEvaluationView:initWarTableView()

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


function OLegendBattleEvaluationView:cellSizeForTable(tab, idx)
    local luaIndex  = idx + 1

	local itemData =  self.evaluationArray[luaIndex]
    local row = math.ceil(#itemData.enemtyArr /COLUMN_MAX)
    local height =  150 + (row - 1)  * 84 
	return 529,height
   -- return 529,150
end 

function OLegendBattleEvaluationView:tableCellAtIndex(tab, idx)

	if idx >= #self.evaluationArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.evaluationArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = BattleEvaluationCell:create() --默认为0
	end

	cell:refreshCell(itemData,luaIndex)

	return cell

end 

function OLegendBattleEvaluationView:numberOfCellsInTableView()
    return #self.evaluationArray
end 





---------------------BattleEvaluationCell-----------------------

function BattleEvaluationCell:create()
	  
    local view = BattleEvaluationCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"BattleEvaluationCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function BattleEvaluationCell:init()

	return true 
end 

function BattleEvaluationCell:refreshCell(params,luaIndex)
    self.ui.m_pLabelEvalu:setString(getLang(params.evaluation.name))
     
    self.ui.m_pScale9SpriteBg1:setVisible(false)
    self.ui.m_pScale9SpriteBg:setVisible(false)
    self.viewBg = nil 
    if params.evaluation.level == 2 then
        self.ui.m_pNode2:setVisible(false)
        self.ui.m_pNode1:setVisible(true)
        -- self.ui.m_pLabelEvalu:setColor(cc.c3b(251,235,187))
        self.ui.m_pScale9SpriteBg1:setVisible(true)
        self.viewBg  = self.ui.m_pScale9SpriteBg1
    elseif  params.evaluation.level == 1 then 
        self.ui.m_pNode2:setVisible(true)
        self.ui.m_pNode1:setVisible(false)
        -- self.ui.m_pLabelEvalu:setColor(cc.c3b(255,36,36))
        self.ui.m_pScale9SpriteBg:setVisible(true)
        self.viewBg  = self.ui.m_pScale9SpriteBg
    else  
        self.ui.m_pNode2:setVisible(false)
        self.ui.m_pNode1:setVisible(false)
        -- self.ui.m_pLabelEvalu:setColor(cc.c3b(251,235,187))
        self.ui.m_pScale9SpriteBg1:setVisible(true)
        self.viewBg  = self.ui.m_pScale9SpriteBg1
    end 
    
    self.viewBg:setContentSize(cc.size(529, 140))

    self.ui.m_pLabelEvalu:setColor(params.evaluation.color)
--    local  powerType =  OL_BattleController.mFightEffect.powerType
--    self.weaponTypeData = OL_Controller:getOutlandLegendModle():getOutlandLegendTypeConfig()
--    local   weaponData = self.weaponTypeData[tostring(powerType)]

--     local sf = CCLoadSprite:call("getSF", weaponData.icon..".png")
--     self.ui.m_pSpriteWeaponType:setSpriteFrame(sf)
	
    
    local offsetX = 20

    self.ui.m_pNodeIocn:removeAllChildren()
    local row = math.ceil(#params.enemtyArr /COLUMN_MAX)
    for index = 1, #params.enemtyArr do 
        local v = params.enemtyArr[index]
        local x = 84 * ((index -1)%COLUMN_MAX )
        local y = - 84 * math.floor((index -1)/COLUMN_MAX)

        local node = cc.Node:create()
        local bg =  CCLoadSprite:call("createSprite","ui_oLegend_kuang_m.png")
        node:addChild(bg)
        local icon =  CCLoadSprite:call("createSprite",v.icon..".png")
        node:addChild(icon)

        local btn = cc.ControlButton:create("", "Helvetica", 18)
        local iconSize = icon:getContentSize() or cc.size(101, 101)
        btn:setPreferredSize(iconSize)
        btn:setAnchorPoint(cc.p(0.5, 0.5))
        local function onClick()
            OL_Controller:openMonsterDetailView(v.monsterId)
        end
        btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

       
        node:addChild(btn)
          
        node:setPosition(ccp(x,y))
        node:setScale(0.6)

        if luaIndex == 1 and index == 1 then

            LuaScriptGuideController:getInstance():addUI("OldKing_Monster_Icon", btn)
            
        end 

        self.ui.m_pNodeIocn:addChild(node)
    end 
  --  self.viewBg:setContentSize(cc.size(529 ,140 + 200 ))
    if row > 1 then 
        self.viewBg:setContentSize(cc.size(529 ,140 + (row - 1) * 84 ))
        self.ui.m_pNode3:setPositionY((row - 1) * 84)
    end 
end 

return OLegendBattleEvaluationView