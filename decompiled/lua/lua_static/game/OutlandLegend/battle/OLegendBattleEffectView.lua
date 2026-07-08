
--胜率评估UI

local OLegendBattleEffectView = class("OLegendBattleEffectView",PopupBaseView)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

local   BattleEffectCell = class("BattleEffectCell",cc.Layer)
local   BattleAttributeCell = class("BattleAttributeCell",cc.Layer)
local   COLUMN_MAX = 6
local   weaponTypeData = OL_Controller:getOutlandLegendModle():getOutlandLegendTypeConfig()

local   tittle_name = {
    ["1"] = "52902749",
    ["2"] = "52902746",
    ["3"] = "52902747",
    ["4"] = "52902748",
}
function OLegendBattleEffectView:create(params)

   

    local view = OLegendBattleEffectView.new()
    Drequire("game.OutlandLegend.battle.OLegendBattleEffectView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendBattleEffectView:ctor()
  
 
end


function OLegendBattleEffectView:initEffectArr()
    
    local  main_weapon = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Weapon)
	local  armor = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Armor)
	local  subWeapon = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.SecondaryWeapon)

    local  tmpArr = {}
    

    self.effectArr = {}
    
    
    if main_weapon then 
        local data = {}
        data.type = 1
        data.config = main_weapon.config
        self.effectArr[#self.effectArr + 1] = data 
        table.insert(tmpArr,main_weapon)
    end 
    
    for index = 1,3 do 
        
         local data = {}
         data.type  = index + 1 
         data.arr = {}
         self.effectArr[#self.effectArr + 1] = data
     
    end 
   
    if armor then 
        table.insert(tmpArr,armor)
    end 
    
    if subWeapon then 
        table.insert(tmpArr,subWeapon)
    end 

    for index = 1,#tmpArr do 
        local d = tmpArr[index]
    
        if d.config.power and  d.config.power ~= "" then 

            if tonumber(d.config.power) > 0  then 
                local data = {}
                data.config = d.config
                data.num = tonumber(d.config.power)
                table.insert(self.effectArr[2].arr,data) 
            end 
          
         end 

         if d.config.power_bonus and  d.config.power_bonus ~= "" then 

            if tonumber(d.config.power_bonus) > 0  then 
                local data = {}
                data.config = d.config
                data.num = tonumber(d.config.power_bonus)
               table.insert(self.effectArr[3].arr,data) 
            end 
           
         end 

         if d.config.luck and  d.config.luck ~= "" then 
            if tonumber(d.config.luck) > 0  then 
                local data = {}
                data.config = d.config
                data.num = tonumber(d.config.luck)
                table.insert(self.effectArr[4].arr,data) 
            end 
           
         end 
    end 
    
    self:initWarTableView()
end 

--miniMap
function OLegendBattleEffectView:initView(params)
    
   self.effectArr = {}
   self.ui.m_pLabelTittle:setString(getLang("52903011"))
 
   self:registerTouch()
   
 

   self.effectTypeData = OL_Controller:getOutlandLegendModle():getSetings_effect_type()

   self:initEffectArr()
   return true
end



function OLegendBattleEffectView:registerTouch(  )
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



 function OLegendBattleEffectView:onTouchBegan( x,y )
    --可解锁
   
    return true  
end 


function OLegendBattleEffectView:onTouchEnded(x, y)

	if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end

end 

function OLegendBattleEffectView:onTouchMoved(x, y)

end

function OLegendBattleEffectView:onEnter()
      
end 

function OLegendBattleEffectView:onExit()
 
end 

function OLegendBattleEffectView:onButtonClose()
    self:call("closeSelf")
end 

function OLegendBattleEffectView:initWarTableView()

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


function OLegendBattleEffectView:cellSizeForTable(tab, idx)
    local luaIndex  = idx + 1

	local itemData =  self.effectArr[luaIndex]
    local height = 150
    if  itemData.type ~= 1 then 
        local row = #itemData.arr 
        if row > 0 then 
            height =  150 + (row - 1)  * 70 
        end 
       
    end 
  
	return 529,height
   -- return 529,150
end 

function OLegendBattleEffectView:tableCellAtIndex(tab, idx)

	if idx >= #self.effectArr then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.effectArr[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = BattleEffectCell:create() --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function OLegendBattleEffectView:numberOfCellsInTableView()
    return #self.effectArr
end 





-- ---------------------BattleEffectCell-----------------------

function BattleEffectCell:create()
	  
    local view = BattleEffectCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"BattleEffectCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function BattleEffectCell:init()

	return true 
end 

function BattleEffectCell:refreshCell(params)
     
    
     
 --   self.ui.m_pNodeIcon:setVisible(params.type == "1")
    self.ui.m_pLabelNUM:setVisible(params.type ~= 1)
    self.ui.m_pNodeAttribute:removeAllChildren()
    self.ui.m_pLabelTTF3:setString(getLang(tittle_name[tostring(params.type) ]))
    self.ui.m_pScale9SpriteBg1:setContentSize(cc.size(529 ,140))
    self.ui.m_pNode2:setPositionY(0)
    self.ui.m_pMarqueeNothing:setString(getLang("52903484"))
    self.ui.m_pMarqueeNothing:setVisible(false)
     if params.type == 1 then 
     --  weaponTypeData   return "52902690"
	    
        local cell = BattleAttributeCell:create(params.type,params.config)
        self.ui.m_pNodeAttribute:addChild(cell)
     else 
      
        if params.arr and #params.arr > 0 then 
            self.ui.m_pMarqueeNothing:setVisible(false)
            local total = 0
            for index = 1 , #params.arr  do 
                local data = params.arr[index]
                local cell = BattleAttributeCell:create(params.type,data)
                local poy = - (index  - 1)  * 64
                cell:setPositionY(poy)
                self.ui.m_pNodeAttribute:addChild(cell)
                total = total + tonumber(data.num)
            end 
            
            if params.type == 2 or params.type == 4 then 
                self.ui.m_pLabelNUM:setString(total)
            else 
          
                self.ui.m_pLabelNUM:setString(total.."%")
            end 
             
            local row  = #params.arr
            if row > 1 then 
                self.ui.m_pScale9SpriteBg1:setContentSize(cc.size(529 ,140 + (row - 1) * 70 ))
                self.ui.m_pNode2:setPositionY((row - 1) * 70)
            end 
        else 
            self.ui.m_pMarqueeNothing:setVisible(true)
        end 
      
        
        
     end 

   
end 


function BattleAttributeCell:create(type,params)
    local view = BattleAttributeCell:new()
    utils.getExtendClass( "Template_ui" ):create(view,"BattleAttributeCell.ccbi",0,nil,true,nil)
	if view:initView(type,params) then
		return  view
	end 
	
	return nil 
end 

function BattleAttributeCell:initView(type,params)
    self.ui.m_pNodeType:setVisible(type == 1)
    self.ui.m_pLabelNum:setVisible(type ~= 1)
    
   
    if type == 1 then 
        local weaponData = weaponTypeData[params.power_type]
        local bgIcon = CCLoadSprite:createSprite(weaponData.icon .. ".png")
        bgIcon:setScale(0.8)
        self.ui.m_pNodeType:addChild(bgIcon)
        
        self.ui.m_pMarquee7:setString(getLang(params.name))

        local tbl = {itemId = params.id,type = 9, num =0}

        LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeIcon,42, nil,nil, nil, false)
        --m_pNodeIcon
    else 
        local tbl = {itemId = params.config.id,type = 9, num =0}
        self.ui.m_pMarquee7:setString(getLang(params.config.name))
        LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeIcon,42, nil,nil, nil, false)

        if type == 2 or type == 4 then 
            self.ui.m_pLabelNum:setString(params.num)
        else 
            self.ui.m_pLabelNum:setString(params.num .."%")
        end 
       
    end 
    
    
    return true
end 

return OLegendBattleEffectView