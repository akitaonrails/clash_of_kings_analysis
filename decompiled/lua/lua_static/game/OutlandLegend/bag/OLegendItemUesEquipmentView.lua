
--目前只针对体力进行 后续可做区分
local OLegendItemUesEquipmentView = class("OLegendItemUesEquipmentView",PopupBaseView)
local EquipmentItemCell = class("EquipmentItemCell",cc.Layer)
local OLegendBattleEffectCell = require("game.OutlandLegend.battle.OLegendBattleEffectCell")

local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()


function OLegendItemUesEquipmentView:create(params)

    local view = OLegendItemUesEquipmentView.new()
    Drequire("game.OutlandLegend.bag.OLegendItemUesEquipmentView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendItemUesEquipmentView:ctor()
  
   
end

function OLegendItemUesEquipmentView:initView(params)
   
    self.itemType = params.itemType 
	self.alreadyEquipped = params.alreadyEquipped
	self.selectId = 1
    
	local typename = OLegendItemController:getInstance():getItemTypeName(self.itemType)
	self.ui.m_pLabelTittle:setString(getLang(typename))
 
	self:registerTouch()
	self:initRecommend()
    -- self:initEffect()
	LuaScriptGuideController:getInstance():addUI("OldKing_Information_Equip_Btn", self.ui.m_pControlUse)
	self.ui.m_pButtonGuide:setVisible(CCCommonUtilsForLua:isFunOpenByKey("NewGuideScriptDebugOpen")) 
    return true
end


function OLegendItemUesEquipmentView:onButtonGuide()
	--if CCCommonUtilsForLua:isFunOpenByKey("NewGuideScriptDebugOpen") then 
		local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
		PopupViewController:addPopupView(view)
	--end
end 


function OLegendItemUesEquipmentView:initRecommend()

	local str =  OL_BattleController:getEquipRecommend(self.itemType)
	self.recommendMap = {}
	
	if str ~= "" then 
		local recommendArr = string.split(str,";")
		for _ ,v in pairs(recommendArr) do 
			self.recommendMap[tostring(v)] = v 
		end 
	end 
	
end 

function OLegendItemUesEquipmentView:onTouchBegan( x,y )
    --可解锁
    self.isMove = false 
    self.touchPoint = ccp(x, y)
    return true  
end 


function OLegendItemUesEquipmentView:onTouchEnded(x, y)

	if not touchInside(self.ui.m_pLayerTouch, x, y) and  (not self.isMove) then
        self:call("closeSelf")
    end

end 

function OLegendItemUesEquipmentView:onTouchMoved(x, y)
	if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
		self.isMove = true 
    end
	
end

function OLegendItemUesEquipmentView:refreshItem()

	local arr = OLegendItemController:getInstance():getItemModle():getItemByType(self.itemType)
 
	self.itemArray = {}
     
	if self.alreadyEquipped and  self.alreadyEquipped ~= "" then 

		
		local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.alreadyEquipped)

		if  data then 
			if  self.itemType ==  OLegendItemController.BagType.Weapon and self.recommendMap[data.config.power_type] then 
				data.info.recommen = 1
			elseif self.recommendMap[data.config.id] then 
				data.info.recommen = 1
			else 
				data.info.recommen = 0
			end 
			table.insert(self.itemArray,data)
		end 
		
	end 
    
    
    local recommendArr = {}
    local otherArr = {}
	for  _,v in pairs(arr or {}) do 
		if self.alreadyEquipped ~= _  then 

			if  self.itemType ==  OLegendItemController.BagType.Weapon and self.recommendMap[v.config.power_type] then 
				v.info.recommen = 1
				table.insert(recommendArr,v)
			elseif self.recommendMap[v.config.id] then 
				v.info.recommen = 1
				table.insert(recommendArr,v)
			else 
				v.info.recommen = 0
				table.insert(otherArr,v)
			end 
		end 
	   
	end 
    
    if  self.itemType ==  OLegendItemController.BagType.Intelligence then 
		table.sort(recommendArr,function(a,b)
			return  tonumber(a.config.color)  > tonumber(b.config.color) 
		end)
	else 
		table.sort(recommendArr,function(a,b)
			return  tonumber(a.config.power)  > tonumber(b.config.power) 
		end)
	end 
    
    self.itemArray = self:array_concat(self.itemArray,recommendArr,otherArr)

	self.ui.m_pLabelDes:setVisible(#self.itemArray > 0)
	self.ui.m_pNodeEffect:setVisible(#self.itemArray > 0 and self.itemType ~= OLegendItemController.BagType.Intelligence ) 
	self.ui.m_pLabelName:setVisible(#self.itemArray > 0)
	self.selectId = 1
	self:initWarTableView()
 end

 function OLegendItemUesEquipmentView:array_concat(...)

	-- Combine Multiple Arrays
	-- Usage: combined =  array_concat(T1, T2, T3 ....)
	
		local t = {}
	
		-- [ERROR] 10:26:35: line 49: attempt to get length of global 'arg' (a nil value)
		print (arg.n)
		-- arg.n is nil why ?
	
		for i = 1, arg.n do
			local array = arg[i]
			if (type(array) == "table") then
				for j = 1, #array do
					t[#t+1] = array[j]
				end
			else
				t[#t+1] = array
			end
		end
	
		return t
	end


function OLegendItemUesEquipmentView:initWarTableView()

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

function OLegendItemUesEquipmentView:cellSizeForTable(tab, idx)

	return 120,120
end 


function OLegendItemUesEquipmentView:registerTouch(  )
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

function OLegendItemUesEquipmentView:tableCellAtIndex(tab, idx)

	if idx >= #self.itemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.itemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = EquipmentItemCell:create() --默认为0

		local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:updateSelect(false) 
            end
            self.selectId = index
			self:refreshItemInfo()
        end
        cell:setSelectFun(setSelect)

	end
	cell:refreshCell(itemData,luaIndex,self.selectId,self.itemType)
	return cell

end 

function OLegendItemUesEquipmentView:numberOfCellsInTableView(tab)
   
	return  #self.itemArray
end 
function OLegendItemUesEquipmentView:onButtonClose()
	self:call("closeSelf")
end 


function OLegendItemUesEquipmentView:updateWeaponInfo()
	local itemId = self.itemArray[self.selectId].info.itemId
	local tbl = OLegendItemController:getInstance():getEffectList(itemId)
    for idx = 1, 4 do
        self.ui["m_pNodeEffect"..idx]:removeAllChildren()

        if tbl[idx] then
            local effectNode = OLegendBattleEffectCell:create(tbl[idx])
            effectNode:setPosition(ccp(-60,-66))
            self.ui["m_pNodeEffect"..idx]:addChild(effectNode)
        end
    end
end


function OLegendItemUesEquipmentView:refreshItemInfo()

	if  #self.itemArray == 0 then
		return  
	end 
	local data =  self.itemArray[self.selectId]
     
	if data then 
		self.ui.m_pLabelName:setString(getLang(data.config.name))
		self.ui.m_pLabelDes:setString(getLang(data.config.desc))
		self.ui.m_pScrollView18:setContentSize(self.ui.m_pLabelDes:getContentSize())
		local scrollview = tolua.cast(self.ui.m_pScrollView18, "cc.ScrollView")
		scrollview:setContentOffset(ccp(0, 100 - self.ui.m_pScrollView18:getContentSize().height))
	end    

	local tmpData  =  OLegendItemController:getInstance():getItemModle():getItemById(self.alreadyEquipped)
 --	self.ui.m_pControlUse:setEnabled(self.alreadyEquipped ~= data.info.itemId) 
	if self.alreadyEquipped == data.info.itemId and  self.itemType == OLegendItemController.BagType.Weapon then 
		self.ui.m_pControlUse:setEnabled(false)
	else 
		self.ui.m_pControlUse:setEnabled(true)
	end 
 
    local btnStr =  self.alreadyEquipped == data.info.itemId and  getLang("119003") or getLang("111758")
	self.ui.m_pLabelBtn:setString(btnStr)


	-- self.effectNode["power"]:setValue(data.config.power or 0)
	-- self.effectNode["luck"]:setValue((data.config.luck or 0) .."%")
	-- self.effectNode["powerBonusNode"]:setValue((data.config.power_bonus or 0).."%")
	self:updateWeaponInfo()

end 

function OLegendItemUesEquipmentView:refreshView()
	if  self.itemType == OLegendItemController.BagType.Intelligence then 
		LuaController:flyHint("", "", getLang("52903482"))
	else 
		LuaController:flyHint("", "", getLang("52903481"))
	end 
	self:call("closeSelf")
end 
function OLegendItemUesEquipmentView:onEnter()

	self:refreshItem()
	self:refreshItemInfo()
	gNotifierCenter:listen("USE_TOOL_CALLBACK", self.refreshView, self)
    
    if self.itemType == OLegendItemController.BagType.Intelligence then 

		local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
		local step = dataPoolMgr:getData("dy_OldKing_Information_1_open")
        
		if not (step == 1) then 
			LuaScriptGuideController:getInstance():push("54073544") --情报引导
		end 
		
	end 
	
end 

function OLegendItemUesEquipmentView:onExit()
	gNotifierCenter:ignore("USE_TOOL_CALLBACK", self.refreshView, self)
end 

function OLegendItemUesEquipmentView:onButtonUse()
	    
	
	local tbl =  self.itemArray[self.selectId]
	if 	self.alreadyEquipped == tbl.info.itemId then 
		local cmd = OLegendItemController:getInstance():getItemCmd()
		cmd:removeEquipment(self.itemType)
	else 
		local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(tbl.info.uuid,tbl.info.itemId,count)
	end 
		
end 
--------------------------EquipmentItemCell------------------------------------
function EquipmentItemCell:create()
	  
    local view = EquipmentItemCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendItemCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function EquipmentItemCell:init()

	self:initTouchHandle()

	
	self:setPositionY(20)
    
	return true 
end 

function EquipmentItemCell:initTouchHandle()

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

function EquipmentItemCell:refreshCell(params,index,selectId,itemType)

     self.itemData = params
	 self.index = index 
	 self.ui.m_pNodeNum:setVisible(itemType == OLegendItemController.BagType.Intelligence or itemType == OLegendItemController.BagType.SecondaryWeapon)
	 self.ui.m_pNodeProperty:setVisible(false)
	 if self.itemData.config.power_type and self.itemData.config.power_type ~= "" then 
	    local typeData = 	OL_Controller:getOutlandLegendModle():getOutlandLegendTypeConfig()
		local   weaponData = typeData[self.itemData.config.power_type]
		local sf = CCLoadSprite:call("getSF", weaponData.mini_icon..".png")
		self.ui.m_pSpriteProperty:setSpriteFrame(sf)
		self.ui.m_pNodeProperty:setVisible(true)
	 end 
	 
	 --m_numLabel
	 self.ui.m_picNode:removeAllChildren()
     self.ui.m_pNodeGood:setVisible(params.info.recommen == 1)
	-- local   weaponData = self.weaponTypeData[main_weapon.config.power_type]
 
	 local tbl = {itemId = self.itemData.info.itemId,type = 47, num = self.itemData.info.count}

     LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_picNode,94, nil,self.ui.m_numLabel, nil, false)
	 
	 self:updateSelect(self.index == selectId)

	
end 
function EquipmentItemCell:setSelectFun(fun)
	self.selectFun = fun
end 
function EquipmentItemCell:updateSelect(isSelect)
	self.ui.m_selectSpr:setVisible(isSelect)
end 
function EquipmentItemCell:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
   
	if  isTouchInsideVis(self.ui.m_picBG,x,y) then 
		return true
	end 
    return false  
end

function EquipmentItemCell:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
     
    end
end

function EquipmentItemCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

	if self.selectFun then 
		self.selectFun(self.index)
	end 

	self:updateSelect(true)

end 

return OLegendItemUesEquipmentView