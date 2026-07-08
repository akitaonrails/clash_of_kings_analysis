--[[
    QuickEquipmentDetailMagicIconCell_v2020
    一键换装 - 魔法 槽位 Cell
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailMagicIconCell_v2020 = class("QuickEquipmentDetailMagicIconCell_v2020", function()
    return cc.Layer:create()
end)

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png", --huang
}

local MagicSkillIconBg = {
    [1] = "BG_zhuangbeikuang_lv.png", --lv
    [2] = "BG_zhuangbeikuang_lan.png", --lan
    [3] = "BG_zhuangbeikuang_zi.png", --zi
    [4] = "BG_zhuangbeikuang_cheng.png", --cheng
    [5] = "BG_zhuangbeikuang_huang.png", --huang
}

local SlotBg = {
    [1] = "magicSlotBg_1.png",
    [2] = "magicSlotBg_2.png",
    [3] = "magicSlotBg_3.png",
    [4] = "magicSlotBg_4.png",
    [5] = "magicSlotBg_5.png",
}

function QuickEquipmentDetailMagicIconCell_v2020:create(idx)
    local ret = QuickEquipmentDetailMagicIconCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailMagicIconCell_v2020_ui"):create(ret)
    ret.m_idx = idx
    ret.m_magicWearSkillCellIndex = 1
    ret.m_skillBaseId = ""
    return ret
end

function QuickEquipmentDetailMagicIconCell_v2020:refreshCell(info, idx)
    if nil == info then 
        return
    end
    self.m_info = info
    self.m_idx = idx
    self.ui.m_slotBgNode:removeAllChildren()
    if MagicManager.m_MagicPosColorInfo[tonumber(self.m_idx)+1] then
        local slotColor = MagicManager.m_MagicPosColorInfo[tonumber(self.m_idx)+1]
        local bgPicName = SlotBg[slotColor]
        local bg = CCLoadSprite:call("getSF", bgPicName)
        if bg then
            self.ui.m_slotBg:setSpriteFrame(bg)
        end
        local colorBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", slotColor))
        self.ui.m_slotBgNode:addChild(colorBg)
    end

    self.ui.m_plusSpr:setVisible(false)
    local fadeout = cc.FadeOut:create(0.7)
    local fadein = cc.FadeIn:create(0.7)
    local seq = cc.Sequence:create(fadeout, fadein)
    local action   = cc.RepeatForever:create(seq)
    self.ui.m_plusSpr:stopAllActions()
    self.ui.m_plusSpr:runAction(action)
    
    --lock
    if self.m_info.virtualWear then
        if tonumber(self.m_info.virtualWear) == -1 then
            self.ui.img_lock:setVisible(true)
        elseif tonumber(self.m_info.virtualWear) == 0 then
            self.ui.img_lock:setVisible(false)
        end
    end

    --icon
    self.ui.node_icon:setVisible(false)
    if self.m_info.skillBaseId then
        self.m_skillBaseId = self.m_info.skillBaseId
        local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "icon") .. ".png"
        local frame = CCLoadSprite:call("getSF", iconTxt)
        if frame then
            self.ui.m_iconSprite:setSpriteFrame(frame)
        end
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_iconSprite, not self.m_info.isActived)
        self.ui.node_icon:setVisible(true) 
    elseif self.m_info.virtualWear and tonumber(self.m_info.virtualWear) == 0 and QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_idx) + 1].unLock and tonumber(QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_idx) + 1].unLock) == 1 then 
        self.ui.m_plusSpr:setVisible(true)
    end

    --star
    if self.m_info.star then
        local starTxt = tonumber(self.m_info.star)
        for i=1,5 do
            if starTxt >= i then
                self.ui.node_starLeft:getChildByTag(i):setVisible(true)
            else
                self.ui.node_starLeft:getChildByTag(i):setVisible(false)
            end
        end
    end

    --level
    if self.m_info.level then
        self.ui.txt_name:setString("Lv." .. self.m_info.level)
    end

    --技能背景读取动态资源
    if self.m_info.skillBaseId then
        local iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "color")
        local iconPicName = MagicSkillIconBgTag[tonumber(iconColor)]
        local frame = CCLoadSprite:call("getSF", iconPicName)
        if frame then
            self.ui.img_skillIconBg:setSpriteFrame(frame)
        end
        local bgPicName = MagicSkillIconBg[tonumber(iconColor)]
        local bg = CCLoadSprite:call("createSprite", bgPicName)
        CCCommonUtilsForLua:setSpriteMaxSize(bg, 90)
    end

    if self.m_info.selectedIconIndex and tonumber(self.m_info.selectedIconIndex) == (tonumber(self.m_idx) + 1) then
        self.ui.img_select:setVisible(true)
    else
        self.ui.img_select:setVisible(false)
    end

    -- 是否可解锁 
    self.m_canUnlock = false
    self.m_unlockInfo = ""
    self.ui.node_particle:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("magic_skill_assembly") and self.m_info.unLockInfo and QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_idx) + 1] and QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_idx) + 1].unLock and tonumber(QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_idx) + 1].unLock) == 0 then
        self.ui.node_particle:setVisible(true)
        self.ui.node_particle:removeAllChildren()
        for j=0,2 do
            local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
            particle:setScale(1.1)
            self.ui.node_particle:addChild(particle)
        end
        self.ui.img_lock:setVisible(true)
        self.ui.img_lock:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_suo02.png"))
        self.m_canUnlock = true
        self.m_unlockInfo = self.m_info.unLockInfo
    end
end

function QuickEquipmentDetailMagicIconCell_v2020:onClickSelect(  )
    --如果可以解锁
    if self.m_info.virtualWear and tonumber(self.m_info.virtualWear) == -1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return
    end

    self.ui.img_select:setVisible(true)
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_skillBaseId), "MagicWearIconSkillId")
    dict:setObject(CCString:create(self.m_idx+1), "MagicWearIconTag")
    CCSafeNotificationCenter:postNotification("QuickEquip_V2020.magic.wear.iconClicked", dict)
end


function QuickEquipmentDetailMagicIconCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshClickState, "QuickEquip_V2020.magic.wear.iconClicked")
    -- registerScriptObserver(self, self.showUnlockEffect, "magic.wear.posUnlock")
end

function QuickEquipmentDetailMagicIconCell_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquip_V2020.magic.wear.iconClicked")
    -- unregisterScriptObserver(self, "magic.wear.posUnlock")
end

function QuickEquipmentDetailMagicIconCell_v2020:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.MagicWearIconSkillId and tbl.MagicWearIconTag then
        if tonumber(tbl.MagicWearIconTag) ~= self.m_idx+1 then
            self.ui.img_select:setVisible(false)
        end
    end
end

-- function QuickEquipmentDetailMagicIconCell_v2020:showUnlockEffect(param)
--     local pInt = tolua.cast(param, "CCInteger")
-- 	if pInt then
--         local posNum = pInt:getValue() 
--         if posNum == self.m_idx + 1 then
--             self.ui.unlock_node:removeAllChildren()
--             local format = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/LockOut_%d.plist"
--             for index = 1, 11 do
--                 local particle = ParticleController:call("createParticleForLua", string.format(format, index))
--                 self.ui.unlock_node:addChild(particle)
--             end
--         end
--     end
-- end

return QuickEquipmentDetailMagicIconCell_v2020