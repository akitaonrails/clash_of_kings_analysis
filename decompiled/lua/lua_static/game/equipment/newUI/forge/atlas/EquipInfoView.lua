-- @Author: yanwei
-- @Date: 2022-12-20 16:38:07
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-20 16:38:07
-- 装备图鉴
local EquipInfoView = class('EquipInfoView', PopupBaseView)
local EquipInfoCell = class('EquipInfoCell', cc.Node)
local  EquipForgeController = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

local BottomBtnType = {
    jump = 1,--跳转
    forge = 2,--锻造
}

function EquipInfoView:create(config)
    local view = EquipInfoView.new()

    utils.getExtendClass( "Template_ui" ):create(view,"EquipInfoView.ccbi",0,nil,true,{"onClickAccess"})
    if view:initView(config) then
        return view
    end
end

function EquipInfoView:initView(config)
    if not self:init(true, 0) then
        return false
    end
    
    self:updateBottomType(BottomBtnType.jump)
    self.config = config
    self.m_equipProsCell = {}
    self:updateItemIcon()
     
    self:setTitleName(getLang(self.config.name))
    self:updateEquipPros()

    return true
end

function EquipInfoView:updateBottomType(tpe)
    self.m_btnType = tpe
    local dialog = "672195"
    if tpe == BottomBtnType.jump then
        dialog = "672195"
    elseif tpe == BottomBtnType.forge then
        dialog = "102349"
    end
    ButtonSmoker:setText(self.ui.m_btnAccess, dialog)
end

function EquipInfoView:updateItemIcon()
    local equipInfo = self.config
    local suitIcon = CCLoadSprite:call("createSprite", equipInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    if suitIcon then
        self.ui.m_nodeIcon:addChild(suitIcon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
    end
    local level = self.config.level
    self.ui.m_pLabelLevel:setString(getLang("169628",level))
end


function EquipInfoView:updateEquipPros()
    local equip = self.config
    local equipProsData = EquipForgeController:parseEquipProsData(equip)
    local max = math.max(#equipProsData, #self.m_equipProsCell)
    for i = 1, max do
        local data = equipProsData[i]
        local cell = self.m_equipProsCell[i]
        if cell then
            cell:setVisible(not not data)
        end
        if data then
            if not cell then
                cell = EquipInfoCell:create()
                self.ui.m_nodeEquipPros:addChild(cell)
                cell:setPositionY(-cell:getContentSize().height*(i-1))
                self.m_equipProsCell[i] = cell
            end
            cell:refreshCell(data, i)
        end
    end
end

function EquipInfoView:onClickAccess() 
    --   --  self.itemId
    local equip = self.config
    if self.m_btnType == BottomBtnType.jump then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(equip.id)

        if view then
            PopupViewController:call("addPopupView", view)
        end 
    elseif self.m_btnType == BottomBtnType.forge then
        --锻造
        if equip.no_forge == "2" then 
            --不能锻造
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tonumber(equip.suit_id))
            PopupViewController:call("addPopupView", view)
        elseif equip.reform == '2' then 
            --改造
            local view = Drequire('game.equipment.retrofit.EquipRetrofit'):create(equip)
            PopupViewController:addPopupInView(view)
        else
            --锻造
            local vipView = Drequire("game.equipment.NewEquip.EquipmentCreateView"):create(tonumber(equip.id))
            PopupViewController:addPopupInView(vipView)
            CCSafeNotificationCenter:postNotification("guide_index_change", CCString:create("FR2_1"))
        end
    end
end 
-----------EquipInfoCell--------
function EquipInfoCell:create()
    local cell = EquipInfoCell.new()
    CCBLoadFile('EquipForgeEquipProsCell', cell)
    cell:initView()
    return cell
end

function EquipInfoCell:initView()
    
end

function EquipInfoCell:refreshCell(info, idx)
    local tpe = info.type
    self.m_data = info
    self.m_Label1:setString(getLang(self.m_data.title))
    if tpe == 'fixed' then
        local para = string.split(self.m_data.para , "|")
        if para and para[1] and self.m_data.num then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. string.format("%.2f", tostring(tonumber(self.m_data.num))) .. format2
            self.m_Label3:setString(effectNum )
        end
        local color = EquipmentController:getEquipShowColor(tonumber(info.color))
        self.m_Label1:setColor(color)
        self.m_Label3:setColor(color)
    elseif tpe == 'random' then
        self.m_Label3:setString(self.m_data.num)
        self.m_Label1:setColor(cc.c3b(255, 92, 92))
        self.m_Label3:setColor(cc.c3b(255, 92, 92))
    elseif tpe == 'extra' then
        self.m_Label3:setString(self.m_data.num)
        self.m_Label1:setColor(cc.GREEN)
        self.m_Label3:setColor(cc.GREEN)
    end
end



return EquipInfoView