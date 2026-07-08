--[[ 
    装备宝石：升级界面
    2019.11.8   Awen
 ]]
local EquipmentGemUpgradeView = class("EquipmentGemUpgradeView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemUpgradeView.create(data)
    local view = EquipmentGemUpgradeView.new()
    Drequire("game.equipment.gem.EquipmentGemUpgradeView_ui"):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function EquipmentGemUpgradeView:addGemBg(gemInfo, iconNode)
    -- 背景
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", gemInfo.color)
    local bg =  CCLoadSprite:call("createSprite", bgPath)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 215, true)            
    else
        CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 127, true)
    end
    iconNode:addChild(bg)
end

function EquipmentGemUpgradeView:addGemIcon(gemInfo, iconNode)
    if gemInfo then
        iconNode:removeAllChildren()
            local itemData = {
                type = RewardTypeConfig.R_EQUIPMENT_GEM,
                value = gemInfo
            }
            self:addGemBg(gemInfo, iconNode)
            LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 127, nameLabel, nil, nil, true)
            -- iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
        end
    return _icon
end

function EquipmentGemUpgradeView:initView(data)
    -- dump(data, "EquipmentGemUpgradeView:initView", 10)
	if FunOpenController:isUnlock("fun_gemUpgrade", true) == false then
		return false
	end

    if data == nil or data.uuid == nil then
        return
    end

    self.v_uuid = data.uuid

    self.v_info = EquipmentGemController:getGemInfoByUuid(self.v_uuid)
    -- 图标
    self:addGemIcon(self.v_info, self.ui.m_nodeGem)

    -- 名称
    self.ui.m_labelName:setString(getLang(self.v_info.name))
    self.ui.m_labelName:setColor(EquipmentGemController.getEquipNameColor(self.v_info.color))

    self:refresh()
    return true
end

function EquipmentGemUpgradeView:refresh()
    self.ui.m_btnAutoAdd:setEnabled(true)
    self.ui.m_btnUpgrade:setEnabled(true)

    -- 经验
    self.v_curExp = atoi(self.v_info.exp)
    self:setProp(true)

    -- 底部宝石
    local _tempGems = EquipmentGemController.Gems
    table.sort(_tempGems, function(a, b)
        local aLevel = atoi(a.level)
        local bLevel = atoi(b.level)
        if aLevel ~= bLevel then
            return aLevel < bLevel
        else
            local aColor = atoi(a.color)
            local bColor = atoi(b.color)
            if aColor ~= bColor then
                return aColor < bColor
            else
                local aSubtype = atoi(a.subtype)
                local bSubtype = atoi(b.subtype)
                if aSubtype ~= bSubtype then
                    return aSubtype < bSubtype
                else
                    return atoi(a.exp) > atoi(b.exp)
                end
            end
        end
    end)

    local _curGemColor = atoi(self.v_info.color)
    local _notCostColor = EquipmentGemController:getNotCostColor()

    self.v_gems = {}
    local _temp = {}
    for _,v in ipairs(_tempGems or {}) do
        if v.uuid ~= self.v_uuid and atoi(v.pos) == 0 then
            local _color = atoi(v.color)
            if _color <= _curGemColor and _color ~= _notCostColor then
                v.extra = {type="upgrade", isSelect=false, view=self.ui.m_tableView, noHint=false}
                table.insert(_temp, v)
                if #_temp >= 4 then
                    table.insert(self.v_gems, _temp)
                    _temp = {}
                end
            end
        end
    end
    table.insert(self.v_gems, _temp)
    if #self.v_gems < 3 then
        for i = #self.v_gems, 3 do
            table.insert(self.v_gems, {})
        end
    end
    self.ui:setTableViewDataSource("m_tableView", self.v_gems)
end

function EquipmentGemUpgradeView:setProp(isContinueUp)
    local _curLevel = atoi(self.v_info.level)
    local _maxLevel = atoi(self.v_info.max_lv)
    
    if _curLevel < _maxLevel then
        local _upLevel = _curLevel
        local _upExp = 0
        if isContinueUp then
            local _curProp = EquipmentGemController:getLevelProp(self.v_info.type,EquipmentGemController:getExpKey(self.v_info), self.v_info.color, _upLevel)
            self.v_maxExp = atoi(_curProp.exp)
            _upLevel = _upLevel + 1
            repeat
                if self.v_curExp >= self.v_maxExp + _upExp then
                    if _upLevel < _maxLevel then
                        _curProp = EquipmentGemController:getLevelProp(self.v_info.type, EquipmentGemController:getExpKey(self.v_info), self.v_info.color, _upLevel)
                        if _curProp then
                            _upExp = _upExp + atoi(_curProp.exp)
                        end
                    end
                    _upLevel = _upLevel + 1
                else
                    break
                end
            until _upLevel > _maxLevel
        else
            if self.v_curExp >= self.v_maxExp then
                _upLevel = _upLevel + 1
            end
        end
        self.ui.m_nodeUp:setVisible(true)
        self.ui.m_nodeMax:setVisible(false)

        -- 当前属性
        self.ui.m_labelCurLv:setString(string.format("Lv.%s", _curLevel))
        local _effect, _ = EquipmentGemController:getGemEffectValue(self.v_info, true)
        self.ui.m_labelCurEffect:setString(string.format("%s\n%s", getLang(self.v_info.effect_dialog), _effect))

        -- 升级后属性
        local _level = _upLevel - _curLevel > 1 and 1 or 0
        self.ui.m_labelNextLv:setString(string.format("Lv.%d", _upLevel - _level))
        self.ui.m_labelNextEffect:setString(string.format("%s\n%s", getLang(self.v_info.effect_dialog), EquipmentGemController:getGemEffectValue(self.v_info, true, _upLevel - _level)))
        self.ui.m_labelLevel:setString(math.max(_curLevel, _upLevel - 1))

        local _rate = math.max(self.v_curExp / (self.v_maxExp + _upExp), 0)
        _rate = math.min(_rate, 1)
        self.ui.m_sprRate:stopAllActions()
        local _scale = cc.ScaleTo:create(0.5, _rate, 1)
        self.ui.m_sprRate:runAction(cc.Sequence:create(_scale))
        self.ui.m_labelRate:setString(string.format("%d/%d", self.v_curExp, self.v_maxExp + _upExp))
    else
        self.ui.m_nodeUp:setVisible(false)
        self.ui.m_nodeMax:setVisible(true)
        self.ui.m_labelMaxLv:setString(string.format("Lv.%s", _curLevel))
        self.ui.m_labelMaxEffect:setString(string.format("%s%s", getLang(self.v_info.effect_dialog), EquipmentGemController:getGemEffectValue(self.v_info, true)))
        self.ui.m_labelLevel:setString(_curLevel)

        self.ui.m_labelRate:setString(getLang("221094"))    --221094=已满级
        self.ui.m_sprRate:setScaleX(1)

        self.ui.m_btnAutoAdd:setEnabled(false)
        self.ui.m_btnUpgrade:setEnabled(false)
    end
end

function EquipmentGemUpgradeView:refreshExp(dict)
    local _data = dictToLuaTable(dict)
    if _data and self.v_curExp then
        -- Dprint('EquipmentGemUpgradeView:refreshExp', _data.uuid)
        if _data.opt > 0 then
            self.v_curExp = self.v_curExp + _data.exp
        else
            self.v_curExp = self.v_curExp - _data.exp
        end
        self:setProp(true)
    end
end

function EquipmentGemUpgradeView:onEnter()
    self:setTitleName(getLang("221261"))--221261=宝石
    registerScriptObserver(self, self.refresh, "EquipmentGemUpgradeView:refresh")
    registerScriptObserver(self, self.refreshExp, "EquipmentGemUpgradeView:refreshExp")
end

function EquipmentGemUpgradeView:onExit()
    unregisterScriptObserver(self, "EquipmentGemUpgradeView:refresh")
    unregisterScriptObserver(self, "EquipmentGemUpgradeView:refreshExp")
end

-- 点击自动添加
function EquipmentGemUpgradeView:onClickBtnAutoAdd()
    local _isAdd = false
    if self.v_curExp < self.v_maxExp then
        for _,v in ipairs(self.v_gems or {}) do
            for _,vv in ipairs(v or {}) do
                if vv.extra and self.v_curExp < self.v_maxExp then
                    if atoi(vv.lock) == 0 and vv.extra.isSelect == false then
                        _isAdd = true
                        self.v_curExp = self.v_curExp + EquipmentGemController:getCostExp(vv)
                        vv.extra.isSelect = true
                        self:setProp(false)
                        CCSafeNotificationCenter:postNotification("EquipmentGemCell:refreshState", CCString:create(vv.uuid))
                    end
                else
                    return
                end
            end
        end
    end

    if _isAdd == false then
        local _info = EquipmentGemController:getGemInfoByUuid(self.v_uuid)
        if _info then
            self.v_curExp = atoi(_info.exp)
            self:setProp(true)
        end
        for _,v in ipairs(self.v_gems or {}) do
            for _,vv in ipairs(v or {}) do
                vv.extra.isSelect = false
            end
        end
        CCSafeNotificationCenter:postNotification("EquipmentGemCell:cancelCost")
    end
end

-- 点击升级
function EquipmentGemUpgradeView:onClickBtnUpgrade()
    local _costUuids = {}
    for _,v in ipairs(self.v_gems or {}) do
        for _,vv in ipairs(v or {}) do
            if vv.extra.isSelect then
                table.insert(_costUuids, vv.uuid)
            end
        end
    end
    
    if #_costUuids <= 0 then
        return
    end
    self.ui.m_btnAutoAdd:setEnabled(false)
    self.ui.m_btnUpgrade:setEnabled(false)
    require("game.equipment.gem.EquipmentGemCommand").reqUpgrade(self.v_uuid, _costUuids)
end

return EquipmentGemUpgradeView