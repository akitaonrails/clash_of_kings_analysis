--[[ 
    装备宝石：镶嵌单元格
    2019.11.14   Awen
 ]]
local EquipmentGemInlayCell = class("EquipmentGemInlayCell", function() return cc.Layer:create() end)
EquipmentGemInlayCell.__index = EquipmentGemInlayCell
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemInlayCell:create(idx)
    local ret = EquipmentGemInlayCell.new()
    Drequire("game.equipment.gem.EquipmentGemInlayCell_ui"):create(ret)
    return ret
end

function EquipmentGemInlayCell:refreshCell(info, idx)
    -- dump(info, 'EquipmentGemInlayCell:refreshCell', 10)
    self.v_data = info

    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_nodeBtn:setVisible(false)
    self.ui.m_betterSp:setVisible(false)
    self.betterExist = false

    if self.v_data.hole > 0 then
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_bgGem, false)
        self.ui.m_nodeItem:setVisible(false)

        if self.v_data.gem then
            self.ui.m_btn:setVisible(false)
            if self.v_data.gem.icon then
                local _icon = CCLoadSprite:createSprite(string.format("%s.png", self.v_data.gem.icon))
                self.ui.m_nodeIcon:addChild(_icon)
            end
            self.ui.m_btnTakeOff:setVisible(true)
            self.ui.m_nodeBtn:setVisible(true)
            self.ui.m_labelName:setString(string.format("%s(Lv.%s)", getLang(self.v_data.gem.name), self.v_data.gem.level))
            self.ui.m_labelName:setColor(EquipmentGemController.getEquipNameColor(self.v_data.gem.color))
            self.ui.m_labelEffect:setString(string.format("%s%s", getLang(self.v_data.gem.effect_dialog),EquipmentGemController:getGemEffectValue(self.v_data.gem, true)))

            if atoi(self.v_data.gem.level) >= self.v_data.gem.max_lv then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUp, getLang("260015"))  --260015=已满级
                self.ui.m_btnUp:setEnabled(false)
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUp, getLang("221266"))  --221266=升级
                self.ui.m_btnUp:setEnabled(true)
            end
            
            if EquipmentGemController:isBetterGemExist(self.v_data.gem, self.v_data.site) then
                self.betterExist = true
                self.ui.m_betterSp:setVisible(true)
            end
        else
            self.ui.m_btn:setVisible(true)
            self.ui.m_btn:setEnabled(true)
            self.ui.m_btnTakeOff:setVisible(false)
            self.ui.m_labelName:setString(getLang("221269"))  --221269=未镶嵌
            self.ui.m_labelEffect:setString("")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("221265"))  --221265=镶嵌
        end
    else
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_bgGem, true)
        self.ui.m_labelName:setString(getLang("221270"))  --221270=未开孔
        self.ui.m_btnTakeOff:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("221268"))  --221268=打孔
        self.ui.m_btn:setVisible(true)

        if self.v_data.hole == 0 then
            self.ui.m_btn:setEnabled(true)
            local _rate = atoi(self.v_data.holeRate)
            if _rate >= 100 then
                self.ui.m_labelEffect:setString(getLang("221277")) --221277=必定成功
            elseif _rate > 50 then
                self.ui.m_labelEffect:setString(getLang("221278")) --221278=高概率
            elseif _rate > 25 then
                self.ui.m_labelEffect:setString(getLang("221279")) --221279=中概率
            else
                self.ui.m_labelEffect:setString(getLang("221280")) --221280=低概率
            end
        else
            self.ui.m_btn:setEnabled(false)
        end

        self.ui.m_nodeItem:setVisible(true)
        local tInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.v_data.itemId))
        if tInfo then
            self.v_itemCount = tInfo:call("getCNT")
            self.ui.m_labelCount:setString(string.format("x%d", self.v_itemCount))
            local _iconName = string.format("%s.png", tInfo:getProperty("icon"))
            local _iconFrame = CCLoadSprite:call("getSF", _iconName)
            if _iconFrame then
                self.ui.m_sprIcon:setSpriteFrame(_iconFrame)
                CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_sprIcon, 40)
            end
        end
    end
end

function EquipmentGemInlayCell:refresh(data)
    if data then
        local _pos = tolua.cast(data, "CCInteger"):getValue()
        Dprint('EquipmentGemInlayCell:refresh', _pos)
        if self.v_data.pos == _pos then
            local _fileUtils = cc.FileUtils:getInstance()
            local _dpath = _fileUtils:getWritablePath() .. "dresource/"
            local _json = _dpath .. "skinparticle/gem.json"
            local _atlas = _dpath .. "sk_EquipmentGemSpine_face.atlas"
            if _fileUtils:isFileExist(_json) and _fileUtils:isFileExist(_atlas) then
                local _spine = IFSkeletonAnimation:call("create", _json, _atlas)
                if _spine then
                    self.ui.m_nodeAnim:addChild(_spine)
                    _spine:setAnimation(0, "set", false)
                end
            end
        end
    end
end

function EquipmentGemInlayCell:onEnter()
    registerScriptObserver(self, self.refresh, "EquipmentGemInlayCell:refresh")
end

function EquipmentGemInlayCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemInlayCell:refresh")
end

function EquipmentGemInlayCell:onClickBtn()
    if self.v_data.hole > 0 then
        if FunOpenController:isUnlock("fun_gemInlay", true) then
            if isFunOpenByKey("gem_setting_adjustment") then
                EquipmentGemController:openChangeGemView({equipUuid=self.v_data.eUuid, pos=self.v_data.pos})
            else
                EquipmentGemController:openGemView({type="inlay", equipUuid=self.v_data.eUuid, pos=self.v_data.pos})
            end
        end
    elseif self.v_data.hole == 0 then
        if FunOpenController:isUnlock("fun_equipHole", true) then
            if isCrossServerNow() then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("50005022"))    --50005022=跨服期间禁止装备打孔
                return
            end
            if atoi(self.v_itemCount) > 0 then
                require("game.equipment.gem.EquipmentGemCommand").reqHole(self.v_data.eUuid, self.v_data.pos)
            else
                local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_data.itemId)
                if view then
                    PopupViewController:call("addPopupView", view)
                end
            end
        end
    end
end

function EquipmentGemInlayCell:onClickBtnTakeOff()
    if self.ui.m_btnTakeOff:isVisible() then
        require("game.equipment.gem.EquipmentGemCommand").reqTakeOff(self.v_data.eUuid, self.v_data.pos, self.v_data.gem.uuid)
    end
end

function EquipmentGemInlayCell:onClickBtnChange()
    if isFunOpenByKey("gem_setting_adjustment") then
        EquipmentGemController:openChangeGemView({equipUuid=self.v_data.eUuid, pos=self.v_data.pos, better=self.betterExist, gem=self.v_data.gem})
    else
        EquipmentGemController:openGemView({type="inlay", equipUuid=self.v_data.eUuid, pos=self.v_data.pos, better = self.betterExist, gem = self.v_data.gem})
    end
end

function EquipmentGemInlayCell:onClickBtnUp()
    EquipmentGemController:openUpgradeView(self.v_data.gem)
end

return EquipmentGemInlayCell