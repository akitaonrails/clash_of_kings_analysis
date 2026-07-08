--[[
    WorldCraftRewardMatchCell
    世界争霸-奖励预览Cell
]]

--比赛类型
local MatchEnum =
{
    Normal = 1, --正规赛
    Fun = 2, --娱乐赛
}

--正规比赛阶段
local StageEnum =
{
    Organ = 1, --组队期
    Local = 2, --王国赛
    Group = 3, --小组赛
    Knock = 4, --淘汰赛
}

local NormalStateName = {
    [1] = "",
    [2] = "45000253", -- 45000253=王国赛
    [3] = "45000254", -- 45000254=小组赛
    [4] = "52023008", -- 52023008=淘汰赛（全员奖励）
    [5] = "52023009", -- 52023009=淘汰赛（分配奖励）
    [6] = "690102", -- 单场参战奖励（CoK战队锦标赛）
}

local WorldCraftRewardMatchCell = class("WorldCraftRewardMatchCell", cc.Layer)

function WorldCraftRewardMatchCell:create(cellInfo, parent_view)
    local view = WorldCraftRewardMatchCell.new()
    Drequire("game.worldCraft.match.WorldCraftRewardMatchCell_ui"):create(view)
    if view:initView(cellInfo, parent_view) then
        return view
    end
    return false
end

function WorldCraftRewardMatchCell:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function WorldCraftRewardMatchCell:initView(cellInfo, parent_view)
    self.m_parent = parent_view
    self:setData(cellInfo)
    return true
end

function WorldCraftRewardMatchCell:setData(cellInfo)
    self.m_cellInfo = cellInfo
    
    self.ui.m_matchInfoNode:setVisible(self.m_cellInfo.cellType == 0)
    self.ui.m_conditionNode:setVisible(self.m_cellInfo.cellType == 1)
    self.ui.m_rewardNode:setVisible(self.m_cellInfo.cellType == 2)

    if self.m_cellInfo.cellType == 0 then
        self:setMatchData()
    elseif self.m_cellInfo.cellType == 1 then
        self:setConditionData()
    elseif self.m_cellInfo.cellType == 2 then
        self:setRewardData()
    end
end

function WorldCraftRewardMatchCell:setMatchData()
    --[[
        cellType = 0,
        matchType = 1, -- int        正规赛/娱乐赛，1/2
        stageType = 2, -- int        正规赛有效，王国赛/小组赛/淘汰赛，2/3/4
    ]]
    self.ui.m_matchArrow:setRotation(self.m_cellInfo.isOpen and 90 or 0)
    if self.m_cellInfo.matchType == MatchEnum.Normal then
        self.ui.m_matchTitle:setString(getLang(NormalStateName[self.m_cellInfo.stageType]))
    else
        self.ui.m_matchTitle:setString(getLang("690103")) -- 690103=单场参战奖励（CoK战队邀请赛）
    end
end

function WorldCraftRewardMatchCell:setConditionData()
    self.ui.m_conditionArrow:setRotation(self.m_cellInfo.isOpen and 90 or 0)
    if self.m_cellInfo.conditionType == 0 then
        -- 类型为排名区间
        local isSimpleRank = self.m_cellInfo.endRank == nil or self.m_cellInfo.endRank == self.m_cellInfo.startRank
        --105828=第{0}名
        local rankStr = isSimpleRank and tostring(self.m_cellInfo.startRank) or self.m_cellInfo.startRank.."-"..self.m_cellInfo.endRank
        local title = getLang("105828", rankStr)
        self.ui.m_conditionTitle:setString(title)
    else
        -- 类型为结果胜负
        local rankStr = self.m_cellInfo.result == 1 and getLang("624043") or getLang("624044") -- 624043=胜利 624044=失败
        local title = string.join("", rankStr, " (", getLang("45000809", ">"..tostring(self.m_cellInfo.score)), ")") -- 45000809=个人积分：{0}
        self.ui.m_conditionTitle:setString(title)
    end
end

function WorldCraftRewardMatchCell:setRewardData()
    --[[
        [1] = {
            type =  7,  -- int     道具类型 R_GOODS
            value = {
                id = "200224" ,     -- string  道具id
                num = 5,    -- int     数量
            }
        },
    ]]
    self.ui.m_rewardNode:setVisible(true)
    self.ui.m_iconNode:removeAllChildren()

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

function WorldCraftRewardMatchCell:onClickMatchArrowButton()
    if self.m_cellInfo.cellType == 0 then
        self.ui.m_matchArrow:setRotation(self.m_cellInfo.isOpen and 90 or 0)
        self.m_parent:showHideIndex(self.m_cellInfo.globalIdx)
    end
end

function WorldCraftRewardMatchCell:onClickCondArrowButton()
    if self.m_cellInfo.cellType == 1 then
        self.ui.m_conditionArrow:setRotation(self.m_cellInfo.isOpen and 90 or 0)
        self.m_parent:showHideIndex(self.m_cellInfo.globalIdx)
    end
end

function WorldCraftRewardMatchCell:onEnter()

end

function WorldCraftRewardMatchCell:onExit()

end

return WorldCraftRewardMatchCell
