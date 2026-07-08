--[[
    AmazonAdCell
    亚马逊广告界面 Cell
]]

local AmazonAdCell = class("AmazonAdCell", cc.Layer)

function AmazonAdCell:create(idx)
    local ret = AmazonAdCell.new()
    Drequire("game.Amazon.AmazonAdCell_ui"):create(ret)
    return ret
end

function AmazonAdCell:refreshCell(info, idx)
    self.m_cellInfo = info
    if self.m_cellInfo.cellType == "label" then
        self.ui.m_rewardRoot:setVisible(false)
        self.ui.m_titleRoot:setVisible(true)
        self.ui.m_titleLabel:setString(getLang("103702")..tostring(self.m_cellInfo.cellIndex)) -- 103702=奖励
    elseif self.m_cellInfo.cellType == "reward" then
        self:updateReward()
    end
end

function AmazonAdCell:updateReward()
    self.ui.m_rewardRoot:setVisible(true)
    self.ui.m_titleRoot:setVisible(false)

    local name = ""
    local icon  = ""

    local rewardType = tonumber(self.m_cellInfo.type) or 0
    local value = tonumber(self.m_cellInfo.value) or 0
    local id = 0

    if rewardType == RewardTypeConfig.R_GOODS then
        local valueObj = self.m_cellInfo.value
        id = tonumber(valueObj.id) or 0
        name = RewardController:call("getNameByType", rewardType, id)
        icon = RewardController:call("getPicByType", rewardType, id)
        value = tonumber(valueObj.num) or 0
    elseif rewardType == RewardTypeConfig.R_EFFECT then
        name = CCCommonUtilsForLua:call("getNameById", tostring(value))
        if name == "" then
            if value == 502600 then
                name = getLang("138074")
            elseif value == 502601 then
                name = getLang("138075")
            elseif value == 502602 then
                name = getLang("138076")
            end
        end

        icon = CCCommonUtilsForLua:call("getICon", tostring(value))
        value = 1
    else
        if rewardType == RewardTypeConfig.R_DRAGON_MODEL then
            name = getLang("140357")
        elseif rewardType == RewardTypeConfig.R_DRAGON_RING then
            name = getLang("140358")
        else 
            name = RewardController:call("getNameByType", rewardType, id)
        end

        icon = RewardController:call("getPicByType", rewardType, value)
    end

    self.ui.m_nameLabel:setString(name)

    local t = "X" .. CC_CMDITOA(value)
    if rewardType == RewardTypeConfig.R_EFFECT then t = "" end
    self.ui.m_numLabel:setString(t)

    local color = 2
    if rewardType == RewardTypeConfig.R_GOODS then
        local toolInfo = ToolController:call("getToolInfoByIdForLua", id)
        if toolInfo then
            color = toolInfo:getProperty("color")
        end
    elseif (rewardType == RewardTypeConfig.R_EFFECT or rewardType == RewardTypeConfig.R_CRYSTAL or rewardType == RewardTypeConfig.R_WIN_POINT 
        or rewardType == RewardTypeConfig.R_GOLD or rewardType == RewardTypeConfig.R_DRAGON_MODEL or rewardType == RewardTypeConfig.R_DRAGON_RING) then
        color = 5
    end

    local colorBg = CCCommonUtilsForLua:call("getToolBgByColor", color)
    local iconBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 60, true)
    self.ui.m_iconNode:addChild(iconBg, -100)

    local spr = CCLoadSprite:call("createSprite", icon)
    CCCommonUtilsForLua:setSpriteMaxSize(spr, 50)
    self.ui.m_iconNode:addChild(spr)

    if self.ui.m_rewardCountLabel then
        if self.m_cellInfo.rewardCount and self.m_cellInfo.rewardCount > 0 then
            self.ui.m_rewardCountLabel:setVisible(true)
            self.ui.m_rewardCountLabel:setString(getLang("52023014", self.m_cellInfo.rewardCount)) -- 52023014={0}份
            self.ui.m_numLabel:setPositionX(460)
        else
            self.ui.m_rewardCountLabel:setVisible(false)
            self.ui.m_numLabel:setPositionX(527)
        end
    end
end

function AmazonAdCell:onEnter()

end

function AmazonAdCell:onExit()

end

return AmazonAdCell
