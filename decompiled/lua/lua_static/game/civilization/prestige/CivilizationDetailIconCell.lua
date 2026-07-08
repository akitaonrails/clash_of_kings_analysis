local iconWidth = 70
-------------------------------------------- CivilizationDetailIconCell Start --------------------------------------------
local CivilizationDetailIconCell = class("CivilizationDetailIconCell", function()
    return cc.Layer:create()
end)

function CivilizationDetailIconCell:create(data, curLevel, touchFunc, parent)
    local ret = CivilizationDetailIconCell.new()
    Drequire("game.civilization.prestige.CivilizationDetailIconCell_ui"):create(ret)
    if ret:initView(data, curLevel, touchFunc, parent) == false then
      return nil
    end
    return ret
end

function CivilizationDetailIconCell:initView( data , curLevel, touchFunc, parent)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self._touchFunc = touchFunc
    self._parent = parent

    local name = nil
    local civi_desc = nil
    local itemId = ""
    local iconName = nil
    
    self.ui.m_iconNode:removeAllChildren()
    if data.type == 3 then
        -- buff 类
        local idTbl = CivilizationController:getCivilizationFeatureIdTbl()
        if not idTbl[data.id] then
            return false
        end
        local effectData = idTbl[data.id]
        iconName = effectData.effect_icon
        name = getLang(effectData.dialog)
        -- local tmp = string.split(effectData.effect, ";")
        civi_desc = getLang(effectData.effect_dialog, effectData.effectValue)
    elseif data.type == 1 then
        if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
            CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
        end
        iconName = CCCommonUtilsForLua:call("getPropById", data.id, "pic")
        name = getLang(CCCommonUtilsForLua:call("getPropById", data.id, "name"))
        civi_desc = getLang(CCCommonUtilsForLua:call("getPropById", data.id, "desc"))
    elseif data.type == 2 then
        iconName = CCCommonUtilsForLua:call("getPropById", data.id, "head_icon")
        name = getLang(CCCommonUtilsForLua:call("getPropById", data.id, "name"))
        civi_desc = getLang(CCCommonUtilsForLua:call("getPropById", data.id, "desc"))
    end

    if name then
        self.ui.m_nameLabel:setString(name)
        self.m_name = name
    end
    if civi_desc then
        self.m_desc = civi_desc
    end
    self.ui.m_iconNode:removeAllChildren()
    if iconName then
        local spr = CCLoadSprite:call("createSprite", iconName..".png")
        if spr then
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, iconWidth, true)
            self.ui.m_iconNode:addChild(spr)
            if curLevel == data.unlock_level then
                local particle = ParticleController:call("createParticle", "DragonSkill_0")
                self.ui.m_iconNode:addChild(particle)
                particle:setPosition(cc.p(-2, -2))
                particle:setContentSize(CCSize(9999, 9999))
            end
            self.m_spr = spr
        end
    end

    if curLevel < data.unlock_level then
        self.ui.m_nameLabel:setColor(cc.c3b(127, 127, 127))
        if self.m_spr then
            CCCommonUtilsForLua:call("setSpriteGray", self.m_spr, true)
        end
    else
        self.ui.m_nameLabel:setColor(cc.c3b(173, 136, 99))
    end

    return true
end

function CivilizationDetailIconCell:refreshCell(info , idx)
end

function CivilizationDetailIconCell:onEnter()
end

function CivilizationDetailIconCell:onExit()
end

-- 显示框太小，且新版数据表格没有配置显示逻辑，再修改
function CivilizationDetailIconCell:onTouchBegan(x, y)
    self.touchType = nil
    if self._parent:isVisible(true) and touchInside(self.ui.spr_bg, x, y) and touchInside(self._parent, x, y) and self._touchFunc then
        self.touch_x = x
        self.touch_y = y
        self.touchType = 1
        local newPos = cc.p(x, y)
        self._touchFunc(true, self.m_name, self.m_desc, newPos)
        return true
    end
end
function CivilizationDetailIconCell:onTouchMoved(x, y)
    if self.touchType == 1 then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self._touchFunc(false)
            self.touchType = nil
        end
    end
end
function CivilizationDetailIconCell:onTouchEnded(x, y)
    if self.touchType == 1 then
        self._touchFunc(false)
        self.touchType = nil
    end
end

-------------------------------------------- CivilizationDetailIconCell End --------------------------------------------

return CivilizationDetailIconCell