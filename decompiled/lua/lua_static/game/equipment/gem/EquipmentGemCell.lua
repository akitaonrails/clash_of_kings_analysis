--[[ 
    装备宝石：单元格
    2019.11.8   Awen
 ]]

local EquipmentGemCell = class("EquipmentGemCell", function() return cc.Layer:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
local COL = 4

function EquipmentGemCell:create()
    local view = EquipmentGemCell.new()
    Drequire("game.equipment.gem.EquipmentGemCell_ui"):create(view)
    view:initView()
    return view
end

function EquipmentGemCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function EquipmentGemCell:refreshCell(info, idx)
    -- dump(info, 'EquipmentGemCell:refreshCell', 10)
    self.v_data = info
    self.m_sprIcon = {}
    for i = 1, COL do
        local _nodeIcon = self.ui["m_nodeIcon" .. i]
        local _nodeSel = self.ui["m_nodeSel" .. i]
        local _labelName = self.ui['m_labelName' .. i]
        local _labelLevel = self.ui['m_labelLevel' .. i]
        local _nodeBg = self.ui['m_sprBg' .. i]
        local _nodeRec = self.ui['m_recommendNode' .. i]
        local _nodeLock = self.ui['m_nodeLock' .. i]

        _nodeIcon:removeAllChildren()
        _nodeSel:setVisible(false)
        _nodeBg:setVisible(true)
        _nodeRec:setVisible(false)
        _nodeLock:setVisible(false)
        
        if info[i] then
            _nodeSel:setVisible(info[i].extra and info[i].extra.isSelect)
            _nodeBg:setVisible(not (info[i].extra and info[i].extra.isSelect))
            self:addGemIcon(info[i], _nodeIcon, _labelName, _labelLevel, info[i].extra and info[i].extra.noHint, info[i].extra and info[i].extra.noParticle)
            if info[i].recommend then 
                _nodeRec:setVisible(true)
            end

            if info[i].extra.type == "upgrade" then
                _nodeLock:setVisible(true)
                local frameName = atoi(info[i].lock) == 0 and "ICON_suo02.png" or "ICON_suo01.png"
                local frame = CCLoadSprite:call("getSF", frameName)
                local sprLock = self.ui["m_sprLock" .. i]
                if frame then
                    sprLock:setSpriteFrame(frame)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', sprLock, 50)
                    sprLock:setVisible(true)
                else
                    sprLock:setVisible(false)
                end
            end
        else
            _labelLevel:setString("")
            _labelName:setString("")
        end
    end
end

function EquipmentGemCell:addGemIcon(gemInfo, iconNode, nameLabel, levelLabel, noHint, noParticle)
    if gemInfo then
        iconNode:removeAllChildren()
        if noHint then
            if nameLabel then
                local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(gemInfo.id), "name")
                nameLabel:setString(getLang(nameId))
            end
            local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(gemInfo.id), "icon")..".png"
            local iconSpr = CCLoadSprite:call("createSprite", iconPath)
            CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 90, true)
            local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(gemInfo.color))
            local bg =  CCLoadSprite:call("createSprite", bgPath)
            iconNode:addChild(bg)
            iconNode:addChild(iconSpr)            
        else
            local itemData = {
                type = RewardTypeConfig.R_EQUIPMENT_GEM,
                value = gemInfo
            }
            LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 127, nameLabel, nil, nil, true)
            -- iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
        end

        if nameLabel then
            nameLabel:setColor(EquipmentGemController.getEquipNameColor(gemInfo.color))
        end

        if levelLabel then
            local _level = tonumber(gemInfo.level) or 1
            levelLabel:setString(string.format("Lv.%d", _level))
        end
        return _icon
    end
end

function EquipmentGemCell:setCost(index)
    -- Dprint('EquipmentGemCell:setCost', index)
    if atoi(self.v_data[index].lock) > 0 then
        return
    end

    self.v_data[index].extra.isSelect = not self.v_data[index].extra.isSelect

    self.ui["m_nodeSel" .. index]:setVisible(self.v_data[index].extra.isSelect)
    self.ui["m_sprBg" .. index]:setVisible(not self.v_data[index].extra.isSelect)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.v_data[index].uuid), "uuid")
    local _totalExp = EquipmentGemController:getCostExp(self.v_data[index])
    dict:setObject(CCString:create(tostring(_totalExp)), "exp")
    if self.ui["m_nodeSel" .. index]:isVisible() then
        dict:setObject(CCInteger:create(1), "opt")
    else
        dict:setObject(CCInteger:create(0), "opt")
    end
    CCSafeNotificationCenter:postNotification("EquipmentGemUpgradeView:refreshExp", dict)
end

function EquipmentGemCell:refreshState(cdata)
    if cdata then
        local _uuid = tolua.cast(cdata, "CCString"):getCString()
        if _uuid then
            -- Dprint('EquipmentGemCell:refreshState', _uuid)
            for i,v in ipairs(self.v_data or {}) do
                if v and v.uuid == _uuid then
                    self.ui["m_nodeSel" .. i]:setVisible(v.extra.isSelect)
                    self.ui["m_sprBg" .. i]:setVisible(not v.extra.isSelect)
                end
            end
        end
    end
end

function EquipmentGemCell:cancelCost()
    for i = 1, COL do
        if self.v_data[i] then
            self.v_data[i].extra.isSelect = false
        end
        self.ui["m_nodeSel" .. i]:setVisible(false)
        self.ui["m_sprBg" .. i]:setVisible(true)
    end
end

function EquipmentGemCell:refreshState2(cdata)
    if cdata then
        local _uuid = tolua.cast(cdata, "CCString"):getCString()
        if _uuid then
            -- Dprint('EquipmentGemCell:refreshState', _uuid)
            for i,v in ipairs(self.v_data or {}) do
                if v and v.uuid == _uuid then
                    self.ui["m_nodeSel" .. i]:setVisible(true)
                    self.ui["m_sprBg" .. i]:setVisible(false)
                else
                    self.ui["m_nodeSel" .. i]:setVisible(false)
                    self.ui["m_sprBg" .. i]:setVisible(true)
                end
            end
        end
    end
end

function EquipmentGemCell:refreshLock(dict)
    if dict then
        local data = dictToLuaTable(dict)
        if data then
            for i,v in ipairs(self.v_data or {}) do
                if v and v.uuid == data.uuid then
                    v.lock = data.lock
                    local frameName = atoi(data.lock) == 0 and "ICON_suo02.png" or "ICON_suo01.png"
                    local frame = CCLoadSprite:call("getSF", frameName)
                    local sprLock = self.ui["m_sprLock" .. i]
                    if frame then
                        sprLock:setSpriteFrame(frame)
                        CCCommonUtilsForLua:call('setSpriteMaxSize', sprLock, 50)
                        sprLock:setVisible(true)
                    else
                        sprLock:setVisible(false)
                    end
                    break
                end
            end
        end
    end
end

function EquipmentGemCell:onEnter()
    registerScriptObserver(self, self.refreshState, "EquipmentGemCell:refreshState")
    registerScriptObserver(self, self.cancelCost, "EquipmentGemCell:cancelCost")
    registerScriptObserver(self, self.refreshState2, "EquipmentGemCell:refreshState2")
    registerScriptObserver(self, self.refreshLock, "EquipmentGemCell:refreshLock")
end

function EquipmentGemCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemCell:refreshState")
    unregisterScriptObserver(self, "EquipmentGemCell:cancelCost")
    unregisterScriptObserver(self, "EquipmentGemCell:refreshState2")
    unregisterScriptObserver(self, "EquipmentGemCell:refreshLock")
end

function EquipmentGemCell:onTouchBegan(x, y)
    local _view = self.v_data[1] and self.v_data[1].extra and self.v_data[1].extra.view
    if _view and isTouchInside(_view, x, y) then
        self.touchx = x
        self.touchy = y
        self.touchMoved = false
        self.touchIndex = 0
        
        for i = 1, COL do
            if isTouchInside(self.ui["m_sprBg" .. i], x, y) then
                self.touchIndex = i
                return true
            end
        end
    end
    return false
end

function EquipmentGemCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function EquipmentGemCell:onTouchEnded(x, y)
    if self.touchMoved then
        return 
    end

    local _data = self.v_data[self.touchIndex]
    if _data and _data.extra then
        if _data.extra.type == "inlay" then
            CCSafeNotificationCenter:postNotification("EquipmentGemCell:refreshState2", CCString:create(self.v_data[self.touchIndex].uuid))

        elseif _data.extra.type == "upgrade" then
            self:setCost(self.touchIndex)

        end
    end
end

function EquipmentGemCell:onClickBtnLock1()
    self:reqLock(1)
end

function EquipmentGemCell:onClickBtnLock2()
    self:reqLock(2)
end

function EquipmentGemCell:onClickBtnLock3()
    self:reqLock(3)
end

function EquipmentGemCell:onClickBtnLock4()
    self:reqLock(4)
end

function EquipmentGemCell:reqLock(index)
    if self.v_data[index] then
        local lock = atoi(self.v_data[index].lock)
        require("game.equipment.gem.EquipmentGemCommand").reqLock(self.v_data[index].uuid, lock == 0 and 1 or 0)
    end
end

return EquipmentGemCell