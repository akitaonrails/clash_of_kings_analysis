-- @Author: yanwei
-- @Date: 2022-12-21 17:17:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-21 17:17:05
-- 锻造cell
local EquipForgeCell = class('EquipForgeCell', CCTableViewCell)

function EquipForgeCell:create()
    local cell = EquipForgeCell.new()
    CCBLoadFile('EquipForgeCell', cell)
    cell:initView()
    return cell
end

function EquipForgeCell:initView()
    local hyperText = "<s 18><c B97546FF><h " .. getLang("149306") .. "@1>"
    local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(250,0), true)
    local anchor = ccp(0.5, 0.5)
    pLabel:setAnchorPoint(anchor)
    self.m_detailNode:addChild(pLabel)
    local function onRegisterHyper() 
        self:touchCell()
    end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
    registerNodeEventHandler(self)
    registerScriptObserver(self, self.onForgeSupportEquipmentSuit, "Msg_x_forge_Support_Equipment_suit")
end

function EquipForgeCell:onCleanup()
    unregisterScriptObserver(self, "Msg_x_forge_Support_Equipment_suit")
end

function EquipForgeCell:onExit()
    unregisterScriptObserver(self, "Msg_x_forge_Support_Equipment_suit")
end

function EquipForgeCell:refreshCell(info, idx, tabIdx)
    self.m_tabIdx = tabIdx
    self.m_cellIdx = idx

    if idx == 0 then 
        LuaScriptGuideController:getInstance():addUI("EquipForge_INF_3", self.m_desGroup)
    end

    self:updateSupportEquipmentSuitGuideNode(info, idx)

    self.m_info = info
    local forgeCfg = info.forgeCfg
    local tpe = forgeCfg.type
    self.m_nodeIcon2:setVisible(false)
    self.m_nodeIcon:removeAllChildren()
    if tpe == '1' then
        -- 套装
        local suitInfo = info.suits[1]
        if not suitInfo then
            return
        end
        local suitIcon = CCLoadSprite:call("createSprite", suitInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if suitIcon then
            self.m_nodeIcon:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end
        self.m_lblName:setString(getLang(suitInfo.group_name))
        self.m_lblDesc:setString(getLang(suitInfo.suit_desc))
        for i = 1, 6 do
            self['m_color'..i]:setVisible(false)
        end
        local j = 0
        for i,v in ipairs(info.suits) do
            local color = tonumber(v.suit_color)
            self['m_color'..(color+1)]:setVisible(true)
            self['m_color'..(color+1)]:setPositionX(j*25)
            j = j+1
        end
        self.m_icon1:removeAllChildren()
        suitIcon = CCLoadSprite:call("createSprite", suitInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if suitIcon then
            self.m_icon1:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 40, true)
        end
        local isRetrofit = suitInfo.reform == '2'
        self.m_nodeIcon2:setVisible(isRetrofit)
    elseif tpe == '2' then
        -- 装备
        local equipInfo = info.equip
        local bgStr = CCCommonUtilsForLua:call("getToolBgByColor", (tonumber(equipInfo.color)))
        local bg = CCLoadSprite:call("createSprite", tostring(bgStr))
        CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 90, true)
        if bg then
            self.m_nodeIcon:addChild(bg)
        end
        local suitIcon = CCLoadSprite:call("createSprite", equipInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if suitIcon then
    	    self.m_nodeIcon:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end
        self.m_lblName:setString(getLang(equipInfo.name))
        self.m_lblDesc:setString(getLang(equipInfo.description))
        for i = 1, 6 do
            self['m_color'..i]:setVisible(false)
        end
        local color = tonumber(equipInfo.color)
        self['m_color'..(color+1)]:setVisible(true)
        self['m_color'..(color+1)]:setPositionX(0)
        self.m_icon1:removeAllChildren()
        local suitId = equipInfo.suit_id
        if not string.isNilOrEmpty(suitId) then
            -- 套装图标
            local suitInfo = EquipmentController:getSuitDataById(suitId)
            suitIcon = CCLoadSprite:call("createSprite", suitInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
            if suitIcon then
                self.m_icon1:addChild(suitIcon)
                CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 40, true)
            end
            local isRetrofit = suitInfo.reform == '2'
            self.m_nodeIcon2:setVisible(isRetrofit)
        else
            -- 装备图标
            suitIcon = CCLoadSprite:call("createSprite", equipInfo.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
            if suitIcon then
                self.m_icon1:addChild(suitIcon)
                CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 40, true)
            end
        end
    end

    for index = 1, 4 do
        local node = self['m_nodeTag'..index]
        local tag = forgeCfg['tag'..index]
        node:setVisible(not string.isNilOrEmpty(tag))
        if not string.isNilOrEmpty(tag) then
            self['m_lblTag'..index]:setString(getLang(tag))
        end
    end
end

--[[
  为指定套装锻造项注册引导节点（forgeCfg.id == 53699926）。
  可选：仅辅助类页签 tabIdx==2（见下方注释）。
  备选：列表第三个位置 idx==2（见下方注释）。
]]
function EquipForgeCell:isSupportEquipmentSuitGuideTarget(info, idx)
    -- 仅辅助类页签时注册（m_btnTab2 / tabIdx == 2）
    -- if tonumber(self.m_tabIdx) ~= 2 then
    --     return false
    -- end
    if not info or not info.forgeCfg then
        return false
    end
    if tostring(info.forgeCfg.id) == "53699926" then
        return true
    end
    -- 备选：写死辅助类 m_nodeList 第三个 cell（0-based 下标 2）
    -- if idx == 2 then
    --     return true
    -- end
    return false
end

function EquipForgeCell:updateSupportEquipmentSuitGuideNode(info, idx)
    if not self:isSupportEquipmentSuitGuideTarget(info, idx) then
        return
    end
    if self.m_desGroup and not tolua.isnull(self.m_desGroup) then
        LuaScriptGuideController:getInstance():addUI("Forge_Support_Equipment_suit", self.m_desGroup)
    end
end

--[[ 引导脚本 PublishC：Msg_x_forge_Support_Equipment_suit ]]
function EquipForgeCell:onForgeSupportEquipmentSuit()
    if not self.m_info then
        return
    end
    if not self:isSupportEquipmentSuitGuideTarget(self.m_info, self.m_cellIdx) then
        return
    end
    self:touchCell()
end

function EquipForgeCell:touchCell()
    -- 点击
    local forgeCfg = self.m_info.forgeCfg
    local tpe = forgeCfg.type
    if tpe == '1' then
        local view = Drequire('game.equipment.newUI.forge.main.EquipForgeSuit'):create(self.m_info)
        PopupViewController:addPopupInView(view)
    elseif tpe == '2' then
        local view = Drequire('game.equipment.newUI.forge.atlas.EquipInfoView'):create(self.m_info.equip)
        view:updateBottomType(2)
        PopupViewController:addPopupInView(view)
    end
end

return EquipForgeCell