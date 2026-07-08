-- @Author: yanwei
-- @Date: 2022-12-20 16:38:07
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-20 16:38:07
-- 装备图鉴
local EquipAtlasMainView = class('EquipAtlasMainView', PopupBaseView)
local EquipAtlasCell = class("EquipAtlasCell", cc.Layer)
local  EquipForgeController = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

function EquipAtlasMainView:create()
    local view = EquipAtlasMainView.new()

    utils.getExtendClass( "Template_ui" ):create(view,"EquipAtlasMainView.ccbi",0,nil,true,{"onClickButton1","onClickButton2"})
    if view:initView() then
        return view
    end
end

function EquipAtlasMainView:initView()
    if not self:init(true, 0) then
        return false
    end

    ButtonSmoker:setText(self.ui.m_btn1, "672189")
	ButtonSmoker:setText(self.ui.m_btn2, "672190")

    self.configs = EquipForgeController:setEquipForgeAtlasData()
    
    self.group  = 1
    self:updateRankButton(1)
    self:updateHelpTable()
    return true
end

function EquipAtlasMainView:getAtlasTblByGroup()
    return self.configs[tostring(self.group)] or {}
end 
function EquipAtlasMainView:updateRankButton(rankType)

	self.ui.m_btn1:setEnabled(not (rankType== 1))
	self.ui.m_btn2:setEnabled(not (rankType== 2)) 

    self.group = rankType

    if self.m_tableView then 
        self.m_tableView:reloadData()
    end 
end 
function EquipAtlasMainView:onClickButton1( )
  
	self:updateRankButton(1)
	
end

function EquipAtlasMainView:onClickButton2( )

	self:updateRankButton(2)
	
end
function EquipAtlasMainView:updateRankView(rankType)


end 


function EquipAtlasMainView:updateHelpTable()
	-- body
     
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_rankNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_rankNode:addChild(self.m_tableView)
end


function EquipAtlasMainView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self:getAtlasTblByGroup() then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self:getAtlasTblByGroup()[luaIdx]

    if not cell then 
        cell = EquipAtlasCell:create(itemData) 
       
    else 
        cell:updateCell(itemData)
    end

	return cell
end

function EquipAtlasMainView:numberOfCellsInTableView()
    return math.ceil(#self:getAtlasTblByGroup() / 4)
end

function EquipAtlasMainView:numberOfGridsInCell()
    return 4
end

function EquipAtlasMainView:gridSizeForTable()
    return 160, 205
end

function EquipAtlasMainView:onEnter()
    self:setTitleName(getLang("672188"))
end 
--------------------EquipAtlasCell-----------------
function EquipAtlasCell:create(subConfig)
	local view = EquipAtlasCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"EquipAtlasCell.ccbi",0,nil,true,{})
	if view:initNode(subConfig) then return view end
end

function EquipAtlasCell:initNode(subConfig)
	

    self:updateCell(subConfig)
    self:registerTouch()
	return true
end


function EquipAtlasCell:updateCell(subConfig)

    self.subConfig = subConfig

    self.configModel = EquipForgeController:getConfigModel()
    self.ui.m_nodeIcon:removeAllChildren()

    local  conType = self.subConfig.forgeCfg.type
    if conType == '1' then
        -- 套装
        local suitInfo = subConfig.suits[1]
        if not suitInfo then
            return
        end
        local suitIcon = CCLoadSprite:call("createSprite", suitInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if suitIcon then
            self.ui.m_nodeIcon:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 84, true)
        end
        self.ui.m_pMarqueeName:setString(getLang(suitInfo.group_name))
        self.ui.m_pMarqueeDes:setString(getLang(suitInfo.suit_desc))
        
        local equips = self.configModel:getEquipsAtlasBySuitId(suitInfo.id)
        self.m_equips = equips;
        if #equips > 0 then
            
            local equip = self.m_equips[1]
            self.ui.m_pLabelTTF12:setString(getLang("102272" , equip.level))
        end

    elseif conType == '2' then
        -- 装备
        
        local equipInfo = subConfig.equip
        local suitIcon = CCLoadSprite:call("createSprite", equipInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if suitIcon then
            self.ui.m_nodeIcon:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end

        local level = subConfig.equip.level
        self.ui.m_pLabelTTF12:setString(getLang("169628",level))
        self.ui.m_pMarqueeName:setString(getLang(equipInfo.name))
       -- self.ui.m_pNodedes:setVisible(false)
        self.ui.m_pMarqueeDes:setString(getLang(equipInfo.description))
    end

end 


function EquipAtlasCell:registerTouch(  )
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end
function EquipAtlasCell:onTouchBegan( x,y )
 --可解锁
    if (isTouchInside(self.ui.itmeBg, x, y)) then
        self.m_touchPoint = ccp(x, y)	
        return true
    end

    return false

end
function EquipAtlasCell:onTouchMoved(x, y)
 
end

function EquipAtlasCell:onTouchEnded(x, y)
   

    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
      self:touchCell()

end

function EquipAtlasCell:touchCell()


    local  conType = self.subConfig.forgeCfg.type
     
    if conType == '1' then
        local view = Drequire('game.equipment.newUI.forge.main.EquipForgeSuit'):create(self.subConfig)
        PopupViewController:addPopupInView(view)
    elseif conType == '2' then
        local view = Drequire('game.equipment.newUI.forge.atlas.EquipInfoView'):create(self.subConfig.equip)
        PopupViewController:addPopupInView(view)
    end
    
end

function EquipAtlasCell:onEnter()

end

function EquipAtlasCell:requestEvent()

end
function EquipAtlasCell:onCleanup()

end
function EquipAtlasCell:onExit()
	
end





return EquipAtlasMainView