--[[
    StrongestLordRankRewardCell_v2021
    最强领主-准备页面-奖励预览Cell
]]

local StrongestLordRankRewardCell_v2021 = class("StrongestLordRankRewardCell_v2021", function()
    return cc.Layer:create()
end)

function StrongestLordRankRewardCell_v2021:create()
    local view = StrongestLordRankRewardCell_v2021.new()
    Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankRewardCell_v2021_ui"):create(view, 0)
    return view
end

function StrongestLordRankRewardCell_v2021:refreshCell(info, idx)
    self.ui.m_nodeTitle:setVisible(false)
    self.ui.m_nodeReward:setVisible(false)
    self.ui.m_iconNode:removeAllChildren()
    
    -- 类型是1000时只显示label 
    local t = tonumber(info.type)
    if t == 1000 then
        self.ui.m_nodeTitle:setVisible(true)
        if info.startRank == info.endRank then
            self.ui.m_labelTitle:setString(getLang("105828", info.startRank) .. getLang("138108"))
        else
            self.ui.m_labelTitle:setString(getLang("105828", string.format("%d-%d", info.startRank, info.endRank)) .. getLang("138108"))
        end
    elseif t == -1000 then --竞技币（特殊道具）
        self.ui.m_nodeReward:setVisible(true)
        local value = info.value
        if value then
            local icon = "militaryRank_honor.png"
            local spr = CCLoadSprite:call("createSprite", icon)
            spr:setAnchorPoint(cc.p(0.5, 0.5))
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48, true)
            self.ui.m_iconNode:addChild(spr)
            local dialog = "620071"
            self.ui.m_nameLabel:setString(getLang(dialog))
            if value.num then
                self.ui.m_cntLabel:setString(tostring(value.num))
            else
                self.ui.m_cntLabel:setString("")
            end
        end
    elseif t == RewardTypeConfig.R_EFFECT then
        self.ui.m_nodeReward:setVisible(true)
        local value = info.value
        local name = CCCommonUtilsForLua:call("getNameById", CC_ITOA(value))
        if name == "" then
            if value == 502600 then
                name = _lang("138074")
            elseif value == 502601 then
                name = _lang("138075")
            elseif value == 502602 then
                name = _lang("138076")
            end
        end
        local icon = CCCommonUtilsForLua:call("getIcon", CC_ITOA(value))
        value = 1
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconBg, 48, true)
        self.ui.m_iconNode:addChild(iconBg)
        
        local spr = CCLoadSprite:call("createSprite", icon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48)
        self.ui.m_iconNode:addChild(spr)
        self.ui.m_cntLabel:setString(value)
        self.ui.m_nameLabel:setString(name)
    elseif t == 7 or t == 14 then
        -- 道具 装备
        self.ui.m_nodeReward:setVisible(true)
        local value = info.value
        if value then
            local colorStr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(CCCommonUtilsForLua:call("getPropById", tostring(value.id), "color")) or 0)
            local colorSpr = CCLoadSprite:call("createSprite", colorStr)
            local icon = CCCommonUtilsForLua:call("getIcon", tostring(value.id))
            local spr = CCLoadSprite:call("createSprite", icon)
            spr:setAnchorPoint(cc.p(0.5, 0.5))
            CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 48, true)
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48, true)
            self.ui.m_iconNode:addChild(colorSpr)
            self.ui.m_iconNode:addChild(spr)
            local dialog = CCCommonUtilsForLua:call("getPropById", tostring(value.id), "name")
            self.ui.m_nameLabel:setString(getLang(dialog))
            if value.num then
                self.ui.m_cntLabel:setString(tostring(value.num))
            else
                self.ui.m_cntLabel:setString("")
            end
        end
    else
        self.ui.m_nodeReward:setVisible(true)
        local type = atoi(info.type)
        local value = atoi(info.value)
        local name = RewardController:call("getInstance"):call("getNameByType", type, value)
        local icon = RewardController:call("getInstance"):call("getPicByType", type, value)
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconBg, 48, true)
        self.ui.m_iconNode:addChild(iconBg)
        
        local spr = CCLoadSprite:call("createSprite", icon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48)
        self.ui.m_iconNode:addChild(spr)
        self.ui.m_cntLabel:setString(value)
        self.ui.m_nameLabel:setString(name)
    end
end

function StrongestLordRankRewardCell_v2021:onRewardButtonClick()
    -- body
end

return StrongestLordRankRewardCell_v2021