-- @Author: yanwei
-- @Date: 2022-12-23 10:35:21
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-23 10:35:21
-- 锻造套装选择
local EquipForgeSuit = class('EquipForgeSuit', PopupBaseView)
local EquipForgeSuitProsCell = class('EquipForgeSuitProsCell', cc.Node)
local EquipForgeEquipProsCell = class('EquipForgeEquipProsCell', cc.Node)

function EquipForgeSuit:create(forgeInfo)
    local view = EquipForgeSuit.new()
    CCBLoadFile('EquipForgeSuit', view)
    if view:initView(forgeInfo) then
        return view
    end
end

function EquipForgeSuit:initView(forgeInfo)
    if not self:init(true, 1) then
        return false
    end
    self.control = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
    self.configModel = self.control:getConfigModel()
    self.m_forgeInfo = forgeInfo
    self.m_suitIdx = #self.m_forgeInfo.suits --选择的套装下标
    self.m_equipIdx = 1
    self.m_suitProsCell = {} --属性cell
    self.m_equipProsCell = {}

    registerTouchHandler(self)
    self:updateView()

    local suits = self.m_forgeInfo.suits
    local suitInfo = suits[self.m_suitIdx]
    if suitInfo then
        self.m_titleTxt:setString(getLang(suitInfo.suit_name))
    end
    CCCommonUtilsForLua:setButtonTitle(self.m_btnForge, getLang('102349'))--102349=锻造
    return true
end

function EquipForgeSuit:updateView()
    --suit
    local suits = self.m_forgeInfo.suits
    local suitInfo = suits[self.m_suitIdx]
    if not suitInfo then
        return
    end
    local suitIcon = CCLoadSprite:call("createSprite", suitInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    if suitIcon then
        self.m_nodeIcon:addChild(suitIcon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 84, true)
    end
    suitIcon = CCLoadSprite:call("createSprite", suitInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    if suitIcon then
        self.m_icon1:addChild(suitIcon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 32, true)
    end
    local isRetrofit = suitInfo.reform == '2'
    self.m_nodeIcon2:setVisible(isRetrofit)
    if isRetrofit then
        self.m_lblIcon2:setString(getLang('672191'))--672191=套件空闲槽位
    end
    self.m_lblIcon1:setString(getLang(suitInfo.suit_name))
    for i = 1, 6 do
        self['m_color'..i]:setVisible(false)
    end
    local j = 0
    for i,v in ipairs(suits) do
        local color = tonumber(v.suit_color)
        self['m_color'..(color+1)]:setVisible(true)
        self['m_color'..(color+1)]:setPositionX(j*70)
        local opacity = 150
        if i == self.m_suitIdx then
            opacity = 255
        end
        self['m_color'..(color+1)]:setOpacity(opacity)
        j = j+1
    end
    self:updateSuitPros()

    --equip
    local equips = self.configModel:getEquipsAtlasBySuitId(suitInfo.id)
    self.m_equips = equips;
    if #equips<=0 then
        return
    end
    for i = 1, 6 do
        local equipNode = self['m_equip'..i]
        local equipInfo = equips[i]
        equipNode:setVisible(not not equipInfo)
        self['m_equipIcon'..i]:removeAllChildren()
        if equipInfo then
            local bgStr = CCCommonUtilsForLua:call("getToolBgByColor", (tonumber(equipInfo.color)))
            local bg = CCLoadSprite:call("createSprite", tostring(bgStr))
            CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 80, true)
            if bg then
                self['m_equipIcon'..i]:addChild(bg)
            end
            suitIcon = CCLoadSprite:call("createSprite", equipInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
            if suitIcon then
                self['m_equipIcon'..i]:addChild(suitIcon)
                CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 90, true)
            end
        end
    end
    self:updateEquipSelect()
end
--刷新点击装备
function EquipForgeSuit:updateEquipSelect()
    local equip = self.m_equips[self.m_equipIdx]
    self.m_lblLevel:setString(getLang("102272" , equip.level))
    local equipNode = self['m_equip'..self.m_equipIdx]
    self.m_sprSelect:setPositionX(equipNode:getPositionX())
    self:updateEquipPros()
end

function EquipForgeSuit:updateSuitPros()
    local suits = self.m_forgeInfo.suits
    local suitInfo = suits[self.m_suitIdx]
    local suitProsData = self.control:parseSuitProsData(suitInfo)
    local max = math.max(#suitProsData, #self.m_suitProsCell)
    for i = 1, max do
        local data = suitProsData[i]
        local cell = self.m_suitProsCell[i]
        if cell then
            cell:setVisible(not not data)
        end
        if data then
            if not cell then
                cell = EquipForgeSuitProsCell:create()
                self.m_nodeSuitPros:addChild(cell)
                cell:setPositionY(-cell:getContentSize().height*(i-1))
                self.m_suitProsCell[i] = cell
            end
            cell:refreshCell(data, i)
        end
    end
end


function EquipForgeSuit:updateEquipPros()
    local equip = self.m_equips[self.m_equipIdx]
    self.m_lblEquipName:setString(getLang(equip.name))
    local equipProsData = self.control:parseEquipProsData(equip)
    local max = math.max(#equipProsData, #self.m_equipProsCell)
    for i = 1, max do
        local data = equipProsData[i]
        local cell = self.m_equipProsCell[i]
        if cell then
            cell:setVisible(not not data)
        end
        if data then
            if not cell then
                cell = EquipForgeEquipProsCell:create()
                self.m_nodeEquipPros:addChild(cell)
                cell:setPositionY(-cell:getContentSize().height*(i-1))
                self.m_equipProsCell[i] = cell
            end
            cell:refreshCell(data, i)
        end
    end
end

function EquipForgeSuit:onTouchBegan(x, y)
    return true
end

function EquipForgeSuit:onTouchMoved(x, y)
    -- body
end

function EquipForgeSuit:onTouchEnded(x, y)
    for i = 1, 6 do
        --check suit
        if isTouchInsideVis(self['m_color'..i], x, y) then
            self:dealTouchSuit(i)
        end
        --check equip
        if isTouchInsideVis(self['m_equipBg'..i], x, y) then
            self:dealTouchEquip(i)
        end
    end
end

function EquipForgeSuit:dealTouchSuit(idx)
    -- 点击套装
    if self.m_suitIdx == idx then
        return
    end
    self.m_suitIdx = idx
    self:updateView()
end

function EquipForgeSuit:dealTouchEquip(idx)
    -- 点击装备
    if self.m_equipIdx == idx then
        return
    end
    self.m_equipIdx = idx
    self:updateEquipSelect()
end

function EquipForgeSuit:onClickExtend()
    --继承规则
    local cfg = self.m_forgeInfo.forgeCfg

    local view = Drequire('game.equipment.newUI.forge.main.EquipForgeExtendRule'):create(cfg)
    PopupViewController:addPopupView(view)
end

function EquipForgeSuit:onClickForge()
    -- 锻造
    local data = self.m_equips[self.m_equipIdx]
    --[[
        no_forge
        "0,可以锻造
        不填,可以锻造
        1,不可锻造，套装界面不显示
        2,不可锻造，套装界面显示“不可锻造标签”"
    ]]
    if data.no_forge == "2" then
        -- 锻造
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tonumber(data.suit_id))
        PopupViewController:call("addPopupView", view)
    elseif data.reform == '2' then
        -- 特殊改造
        local view = Drequire('game.equipment.retrofit.EquipRetrofit'):create(data)
        PopupViewController:addPopupInView(view)
    else
        -- reform=1改造  reform=0或不填锻造
        local vipView = Drequire("game.equipment.NewEquip.EquipmentCreateView"):create(tonumber(data.id))
        PopupViewController:addPopupInView(vipView)
        CCSafeNotificationCenter:postNotification("guide_index_change", CCString:create("FR2_1"))
    end
end

-----------EquipForgeSuitProsCell--------
function EquipForgeSuitProsCell:create()
    local cell = EquipForgeSuitProsCell.new()
    CCBLoadFile('EquipForgeSuitProsCell', cell)
    cell:initView()
    return cell
end

function EquipForgeSuitProsCell:initView()
    
end

function EquipForgeSuitProsCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx

    --特殊装备改造 中,有的套装无任何默认继承的套装，所以显示默认的文本
    if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") and info.para == nil then
        self.m_effectLabel:setString(table.concat({getLang("190002"), "(", info.value,")", ":"}, ''))
        self.m_effNumLabelOrange:setString(getLang(info.show))

        local color = EquipmentController:getEquipShowColor(tonumber(info.equipColor))
        self.m_effNumLabelOrange:setColor(color)
        self.m_effNumLabelGold:setVisible(false)
        return
    end

    local value = info.value -- 几件装备
    local para = info.para --作用号
    local num = info.num --作用号值
    local show = info.show --dialog
    local equipColor = info.equipColor --装备颜色

    self.m_effectLabel:setString(table.concat({getLang("190002"), "(", value,")", ":"}, ''))

    self.m_effNumLabelOrange:setString(getLang(show))
    para = string.split(para, '|')[1]
    local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para))
    local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para))
    local effectNum = format1 .. string.format("%.2f", tostring(tonumber(num))) .. format2
    self.m_effNumLabelGold:setString(effectNum)

    local color = EquipmentController:getEquipShowColor(tonumber(equipColor))
    self.m_effNumLabelOrange:setColor(color)
    self.m_effNumLabelGold:setColor(color)
    self.m_effNumLabelGold:setVisible(true)
end

-----------EquipForgeEquipProsCell--------
function EquipForgeEquipProsCell:create()
    local cell = EquipForgeEquipProsCell.new()
    CCBLoadFile('EquipForgeEquipProsCell', cell)
    cell:initView()
    return cell
end

function EquipForgeEquipProsCell:initView()
    
end

function EquipForgeEquipProsCell:refreshCell(info, idx)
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

return EquipForgeSuit