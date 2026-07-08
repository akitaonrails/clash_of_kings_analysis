-- @Author: tangwen
-- @Desc:   货币组件
-- @Note:   None

local itemComponent = class("itemComponent")
utils.itemComponent = itemComponent

local RewardTypeConfig = RewardTypeConfig

local GetIconHandler = {}
local GetNumHandler = {}
local GetNameHandler = {}
local GetRewardTypeHandler = {}

function itemComponent:ctor( cfg,tType,tId )
    self.m_currCfg = cfg or {
        ['1'] = 'goods',
        ['2'] = 'equip',
        ['3'] = 'dragonSkill',
        ['4'] = 'gem',
    }
    self.m_curType = tType
    self.m_curId = tId
end

function itemComponent:setItem( tType, tId )
    if not self.m_currCfg[tostring(tType)] then
        cclog("unknow currency")
    end

    self.m_curType = tType
    self.m_curId = tId
end

function itemComponent:getShortName(  )
    return self.m_curType and self.m_currCfg[self.m_curType]
end

function itemComponent:isValid(  )
    return not not self.m_curType
end

function itemComponent:getIcon(  )
    local hd = self.m_curType and GetIconHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

function itemComponent:getNum(  )
    local hd = self.m_curType and GetNumHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

function itemComponent:getName(  )
    local hd = self.m_curType and GetNameHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

function itemComponent:getRewardType(  )
    local hd = self.m_curType and GetRewardTypeHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

-- goods
GetIconHandler['goods'] = function ( self )
    local itemId = self.m_curId
    local pic
    if tonumber(itemId) < 10 then    -- 资源
        pic = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(itemId))
    else
        pic = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
    end
    return pic or "blankFrame.png"
end

GetNumHandler['goods'] = function ( self )
    return 0
end

GetNameHandler['goods'] = function ( self )
    local itemId = self.m_curId
    local nameStr
    if tonumber(itemId) < 10 then    -- 资源
        nameStr = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(itemId))
    else
        nameStr = getLang(CCCommonUtilsForLua:call("getPropById", itemId, "name"))

        local vanishTime = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "vanishTime"))
        if vanishTime and vanishTime > 0 then
            local hour = math.floor(vanishTime / 60)
            local day = 0
            if hour > 24 then
                day = math.floor(hour / 24)
                hour = hour - day * 24
            end
            if day > 0 then
                if hour > 0 then
                    nameStr = nameStr..getLang("101506", day, hour)
                else
                    nameStr = nameStr..getLang("101504", day)
                end
            else
                nameStr = nameStr..getLang("101505", hour)
            end
        end
    end
    return nameStr or ""
end

GetRewardTypeHandler['goods'] = function ( self )
    return tostring(RewardTypeConfig.R_GOODS)
end

-- equip
GetIconHandler['equip'] = function ( self )
    local itemId = self.m_curId
    local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(itemId))

    local ebgPath = 'blankFrame.png'
    local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", tonumber(itemId))
    if eInfo then
        local ei_color = eInfo:call("getColor")
        ebgPath = CCCommonUtilsForLua:call("getToolBgByColor", ei_color)
    end

    return epicStr or "blankFrame.png",ebgPath
end

GetNumHandler['equip'] = function ( self )
    return 0
end

GetNameHandler['equip'] = function ( self )
    local itemId = self.m_curId
    local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", tonumber(itemId))
    if not eInfo then
        return ''
    end

    local ei_name = eInfo:call("getName")
    return getLang(ei_name)
end

GetRewardTypeHandler['equip'] = function ( self )
    return tostring(RewardTypeConfig.R_EQUIP)
end

-- dragonSkill
GetIconHandler['dragonSkill'] = function ( self )
    local itemId = self.m_curId
    local color = (tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(self.m_curId), "quality")) or 0)
    local ebgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
    return CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "icon") .. ".png" or 'blankFrame.png',ebgPath
end

GetNumHandler['dragonSkill'] = function ( self )
    return 0
end

GetNameHandler['dragonSkill'] = function ( self )
    return getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(self.m_curId), "name"))
end

GetRewardTypeHandler['dragonSkill'] = function ( self )
    return tostring(RewardTypeConfig.R_DRAGON_SKILL_ID)
end

-- gem
GetIconHandler['gem'] = function ( self )
    local color = (tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(self.m_curId), "color")) or 0)
    local colorPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
    return CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(self.m_curId), "icon")..".png" or 'blankFrame.png',colorPath
end

GetNumHandler['gem'] = function ( self )
    return 0
end

GetNameHandler['gem'] = function ( self )
    return getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(self.m_curId), "name"))
end

GetRewardTypeHandler['gem'] = function ( self )
    return tostring(RewardTypeConfig.R_EQUIPMENT_GEM)
end

return itemComponent