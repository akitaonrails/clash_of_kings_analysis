--[[
    StrongestLordCell_v2021
    最强领主任务Cell
]]

local ActType = {
    PRIMARY  = 1,   -- 普通活动
    ADVANCED = 2,   -- 进阶活动
}

local TaskType = {
    TASK_COLLECT        = 1,    -- 采集
    TASK_MONSTER        = 2,    -- 杀怪
    TASK_TECH           = 3,    -- 科技
    TASK_SOLDIER_BU     = 4,    -- 造兵
    TASK_SOLDIER_QI     = 5,    -- 造兵
    TASK_SOLDIER_GONG   = 6,    -- 造兵
    TASK_SOLDIER_CHE    = 7,    -- 造兵
    TASK_KILL           = 8,    -- 杀敌
    TASK_HEAL           = 9,    -- 治疗
    TASK_SPEED          = 10,   -- 加速
    TASK_HERO           = 11,   -- 招募
    TASK_FORMATION      = 12,   -- 阵法
    TASK_DRAGON         = 13,   -- 龙魂
    TASK_WISH           = 14,   -- 许愿
    TASK_PAY            = 15,   -- 充值
    TASK_GOLD           = 16,   -- 消费
}

local StrongestLordCell_v2021 = class("StrongestLordCell_v2021", cc.Layer)

function StrongestLordCell_v2021:create()
    local view = StrongestLordCell_v2021.new()
    Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordCell_v2021_ui"):create(view)
    if view:initView() then
        return view
    end
end

function StrongestLordCell_v2021:initView()

    return true
end

function StrongestLordCell_v2021:refreshCell(cellInfo, idx)
    self.m_cellInfo = cellInfo
    self.ui.m_taskIcon:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_cellInfo.taskData.icon .. ".png"))
    self.ui.m_taskTitle:setString(getLang(self.m_cellInfo.taskData.name))
    self.ui.m_taskDesc:setString(getLang(self.m_cellInfo.taskData.des))
    if not string.isNilOrEmpty(self.m_cellInfo.taskData.name_color) then
        local color = string.split(self.m_cellInfo.taskData.name_color, "|")
        if #color == 3 then
            self.ui.m_taskTitle:setColor(cc.c3b(unpack(color)))
        end
    end
end

function StrongestLordCell_v2021:onClickBtnInfo()
    local taskData = self.m_cellInfo.taskData
    local type = atoi(taskData.type)
    local scoreStr = self.m_cellInfo.isPrimary and taskData.score or taskData.advScore
    local scoreArr = string.split(scoreStr, "|")
    local conditionArr = string.split(taskData.condition, "|")
    local tipsStr

    if type == TaskType.TASK_COLLECT then
        local dialogArr = {}
        local tipsArr = string.split(taskData.tips, "|")
        for index, value in ipairs(scoreArr) do
            local tempScore = string.split(value, ";")
            local tempCondition = string.split(conditionArr[index], ";")
            table.insert(dialogArr, getLang(tipsArr[index], tempCondition[2], tempScore[2]))
        end
        tipsStr = table.concat(dialogArr, "\n")
    elseif type == TaskType.TASK_MONSTER or (type >= TaskType.TASK_SOLDIER_BU and type <= TaskType.TASK_HEAL) then
        local dialogArr = {}
        for index, value in ipairs(scoreArr) do
            local tempScore = string.split(value, ";")
            table.insert(dialogArr, getLang(taskData.tips, unpack(tempScore)))
        end
        tipsStr = table.concat(dialogArr, "\n")
    elseif type == TaskType.TASK_TECH or type == TaskType.TASK_SPEED or type == TaskType.TASK_PAY or type == TaskType.TASK_GOLD then
        local dialogArr = {}
        for index, value in ipairs(scoreArr) do
            table.insert(dialogArr, getLang(taskData.tips, conditionArr[index], value))
        end
        tipsStr = table.concat(dialogArr, "\n")
    elseif type == TaskType.TASK_HERO then
        local params = {}
        for index, value in ipairs(scoreArr) do
            local tempScore = string.split(value, ";")
            table.insert(params, tempScore[2])
        end
        tipsStr = getLang(taskData.tips, unpack(params))
    elseif type >= TaskType.TASK_FORMATION and type <= TaskType.TASK_WISH then
        tipsStr = getLang(taskData.tips, scoreStr)
    end

    local params = {}
    params.title = getLang("165832") -- 165832=详情
    params.info = tipsStr
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function StrongestLordCell_v2021:onEnter()

end

function StrongestLordCell_v2021:onExit()

end

return StrongestLordCell_v2021