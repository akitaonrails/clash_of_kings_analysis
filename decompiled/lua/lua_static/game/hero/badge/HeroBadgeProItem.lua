-- @Author: yanwei
-- @Date: 2021-04-02 16:58:43
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-02 16:58:43
-- 信物属性cell
local ProIcons = {
    'hushenfu_main_attribute.png',
    'hushenfu_main_attribute.png',
    'hushenfu_hero_attribute.png',
}
local HeroBadgeProItem = class('HeroBadgeProItem', cc.Node)

function HeroBadgeProItem:create()
    local item = HeroBadgeProItem.new()
    CCBLoadFile('HeroBadgeProItem', item)
    item:initView()
    return item
end

function HeroBadgeProItem:initView()
    self.control = HeroBadgeController:getInstance()
    self.configModel = self.control:getConfigModel()
end

function HeroBadgeProItem:refreshItem(info, params, idx)
    self.m_info = info
    self.m_params = params
    self.m_idx = idx
    local pos = params.pos
    self.m_pro1:setVisible(false)
    if pos == 0 then
        self:updateDetail()
    elseif pos == 1 then
        self:updateCellPro()
    elseif pos == 2 then
        self:updateUp()
    end
end

function HeroBadgeProItem:updateDetail()
    if self.m_spAdd then
        self.m_spAdd:setVisible(false)
    end
    -- 详情的属性
    local info = self.m_info
    local name = ''
    local value = ''
    local tpe = info.type
    self.m_pro1:setVisible(true)
    local lblColor = cc.c3b(255, 255, 255)
    local setColor = nil
    if tpe == 1 then
        if info.active then
            local config = info.config
            name = getLang(config.effect_name)
            value = self.control:getEffectStr(config.effect, info.value)

            if self.m_params.showAdvance_data then
                local base_fixed = self.m_params.showAdvance_data.fixed[1]
                local baseValue = self.control:getEffectStr2(base_fixed.config.effect, base_fixed.value)
                local add = atoi(info.value) - atoi(base_fixed.value)
                if self.m_params.showAdvance_data.notShowAdd then
                    value = baseValue
                    setColor = cc.c3b(217, 218, 119)
                else
                    self.m_lblValue1_2:setVisible(true)
                    self.m_lblValue1_2:setString(baseValue)
                    value = add > 0 and self.control:getEffectStr(config.effect, atoi(info.value) - atoi(base_fixed.value)) or ""
                    self.m_spAdd:setVisible(add > 0)
                end
            end
        end
        lblColor = cc.c3b(225,222,154)
        self.m_nodeRule:setVisible(true)
        self.m_sprRule:setVisible(false)
    elseif tpe == 2 then
        if info.active then
            local config = info.config
            name = getLang(config.effect_name)
            value = self.control:getEffectStr(config.effect, info.value)
            self:checkUpNodeVisible()
            self:checkReforge()
        else
            name = getLang('671763', info.star)--671763=提升至{0}星获得随机属性
            value = '???'
            local temp_data = self.control:getRandomData(info.baseConfig.id, info.star)
            if temp_data then
                name = getLang(temp_data.effect_name)
                if self.m_params.showAdvance_data then
                    local item_data = self.m_params.showAdvance_data.random[self.m_idx]
                    if item_data and item_data.active then
                        local baseValue = self.control:getEffectStr2(item_data.config.effect, item_data.value)
                        local add = atoi(temp_data.value_min) - atoi(item_data.value)
                        if self.m_params.showAdvance_data.notShowAdd then
                            value = baseValue
                            setColor = cc.c3b(217, 218, 119)
                        else
                            self.m_lblValue1_2:setVisible(true)
                            self.m_lblValue1_2:setString(baseValue)
                            value = add > 0 and self.control:getEffectStr(item_data.config.effect, atoi(temp_data.value_min) - atoi(item_data.value)) or ""
                            self.m_spAdd:setVisible(add > 0)
                        end
                    end
                end
            end
        end
        self.m_nodeRule:setVisible(true)
        -- adapt
        local adapt = 30
        self.m_lblName1:setPositionX(self.m_lblName1:getPositionX()+adapt)
        local size = self.m_lblName1:getContentSize()
        self.m_lblName1:setContentSize(cc.size(size.width-adapt, size.height))
        self.m_nodeRule:setPositionX(self.m_nodeRule:getPositionX()+adapt)
    elseif tpe == 3 then
        -- special
        local config = info.config
        name = getLang(config.dialog)
        value = self.control:getEffectStr(config.effect, config.value)
        lblColor = cc.c3b(225,222,154)-- 蓝色颜色不明显cc.c3b(164,216,223)
        if not info.active then
            name = name..'('..getLang('169844', info.config.star)..')'--169844={0}星解锁
        end
    end
    if not info.active then
        lblColor = cc.c3b(188, 188, 188)
    end
    self.m_lblName1:setColor(lblColor)
    if self.m_idx == 1 and tpe ~= 2 then
        self.m_sprIcon:setVisible(true)
        self.m_sprIcon:setSpriteFrame(CCLoadSprite:loadResource(ProIcons[tpe]))
    end
    self.m_lblName1:setString(name)
    self.m_lblValue1:setString(value)
    if setColor then
        self.m_lblValue1:setColor(setColor)
    end
    self:updateLayout(self.m_pro1)
end

function HeroBadgeProItem:updateCellPro()
    -- cell展开属性
    -- 详情的属性
    local info = self.m_info
    local name = ''
    local value = ''
    local tpe = info.type
    self.m_pro1:setVisible(true)
    local lblColor = cc.c3b(255, 255, 255)
    if tpe == 1 then
        if info.active then
            local config = info.config
            name = getLang(config.effect_name)
            value = self.control:getEffectStr(config.effect, info.value)
        end
        lblColor = cc.c3b(225,222,154)
    elseif tpe == 2 then
        if info.active then
            local config = info.config
            name = getLang(config.effect_name)
            value = self.control:getEffectStr(config.effect, info.value)
        end
    elseif tpe == 3 then
        -- special
        local config = info.config
        name = getLang(config.dialog)
        value = self.control:getEffectStr(config.effect, config.value)
        lblColor = cc.c3b(225,222,154)
    end
    self.m_lblName1:setColor(lblColor)
    self.m_lblName1:setString(name)
    self.m_lblValue1:setString(value)
    self:updateLayout(self.m_pro1)
end

function HeroBadgeProItem:updateUp()
    -- 升级界面属性显示
    local info = self.m_info
    local name = ''
    local value = ''
    local valueAdd = ''
    local tpe = info.type
    self.m_pro1:setVisible(true)
    local lblColor = cc.c3b(255, 255, 255)
    if tpe == 1 then
        if info.active then
            local config = info.config
            name = getLang(config.effect_name)
            value = self.control:getEffectStr(config.effect, info.value, '%.3f')
            if info.nextLevel then
                valueAdd = self.control:getEffectStr(config.effect, info.add, '%.3f')
            end
        end
        lblColor = cc.c3b(225,222,154)
        self.m_nodeRule:setVisible(true)
        self.m_sprRule:setVisible(false)
    elseif tpe == 2 then
        if info.active then
            local config = info.config
            name = getLang(config.effect_name)
            value = self.control:getEffectStr(config.effect, info.value)
        else
            name = getLang('671763', info.star)--671763=提升至{0}星获得随机属性
            value = '???'
        end
        self.m_nodeRule:setVisible(true)
    elseif tpe == 3 then
        -- special
        local config = info.config
        name = getLang(config.dialog)
        value = self.control:getEffectStr(config.effect, config.value)
        lblColor = cc.c3b(225,222,154)
        if not info.active then
            name = name..'('..getLang('169844', info.config.star)..')'--169844={0}星解锁
        end
    end
    if not info.active then
        lblColor = cc.c3b(188, 188, 188)
    end
    self.m_lblName1:setColor(lblColor)
    if self.m_idx == 1 and tpe ~= 2 then
        self.m_sprIcon:setVisible(true)
        self.m_sprIcon:setSpriteFrame(CCLoadSprite:loadResource(ProIcons[tpe]))
    end
    self.m_lblName1:setContentSize(cc.size(250, 30))
    self.m_lblName1:setString(name)
    self.m_lblValue1:setString('')
    self.m_lblValue1_2:setVisible(true)
    self.m_lblValue1_2:setString(value)
    if info.nextLevel then
        self.m_lblValue1:setString(valueAdd)
        self.m_sprArrow:setVisible(true)
    end
    self:updateLayout(self.m_pro1)
end

function HeroBadgeProItem:checkUpNodeVisible()
    -- 检查属性升级箭头是否可见
    local EPSILON = 0.0001 --根据精度需要 

    self.m_nodeUp:setVisible(false)
    local info = self.m_info
    local config = info.config
    local now = tonumber(info.value)
    local max = tonumber(config.value_max)
    if math.abs(max-now)<EPSILON then
        return
    end
    if max <= now then
        return
    end
    local upEXPConfig = self.configModel:getAttrUpEXPByGroup()
    if upEXPConfig and config.att_up_group and  #upEXPConfig[config.att_up_group] <= info.lv then
        return
    end
    self.m_nodeUp:setVisible(true)
end

function HeroBadgeProItem:onClickInfo()
    local view = Drequire('game.hero.badge.HeroBadgeProsInfo'):create(self.m_info)
    PopupViewController:addPopupView(view)
end

function HeroBadgeProItem:onClickUp()
    -- 属性提升
    -- 开关
    if not isFunOpenByKey('hero_badge_att_upgrade') then
        -- 146313=功能暂未开放，敬请期待！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
        return
    end
    local view = Drequire('game.hero.badge.HeroBadgeUpProsView'):create(self.m_info)
    PopupViewController:addPopupView(view)
end

function HeroBadgeProItem:onClickReforge()
    -- 属性重塑
    local view = Drequire('game.hero.badge.HeroBadgeReforge'):create(self.m_info)
    PopupViewController:addPopupInView(view)
end

function HeroBadgeProItem:updateLayout(referNode)
    -- 更新布局
    self.ccbNode:setContentSize(referNode:getContentSize())
    referNode:setPositionY(self.ccbNode:getContentSize().height/2)
    self.ccbNode:setPosition(cc.p(0, 0))
end

function HeroBadgeProItem:getItemSize()
    return self.ccbNode:getContentSize()
end

function HeroBadgeProItem:checkReforge()
    -- 显示塑造
    local isVisible = self.control:isOpenBadgeReforge()
    local randomCfg = self.m_info.config
    local reforgeCfg = self.configModel:getHeroBadgeReforgeByColorStar(randomCfg.color, randomCfg.star)
    isVisible = isVisible and (not not reforgeCfg)
    self.m_nodeReforge:setVisible(isVisible)
end

function HeroBadgeProItem:hideAllButton()
    self.m_nodeUp:setVisible(false)
    self.m_nodeReforge:setVisible(false)
end

return HeroBadgeProItem