local NationalWarPrepareTaskCell =
    class(
    "NationalWarPrepareTaskCell",
    function()
        return cc.Layer:create()
    end
)

local maxX = 540
local minX = 0

NationalWarPrepareTaskCell.__index = NationalWarPrepareTaskCell

function NationalWarPrepareTaskCell:create(idx)
    local ret = NationalWarPrepareTaskCell.new()
    require("game.NationalWar.NationalWarPrepareTaskCell_ui"):create(ret)
    return ret
end

function NationalWarPrepareTaskCell:refreshCell(info, idx)
    self.ui.m_lblTaskPNum7:setString(info.advance)
    self.ui.m_layerInfo:removeAllChildren()
    local taskIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_task", tostring(info.taskId), "icon")
    local taskName = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_task", tostring(info.taskId), "task_name")
    local taskDesc = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_task", tostring(info.taskId), "buff_dialog")
    local taskStage = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_task", tostring(info.taskId), "stage")
    local buffValue = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_task", tostring(info.taskId), "buff_value")

    local stageArr = string.split(taskStage, ";")
    local buffValueArr = string.split(buffValue, "|")
    local index = -1
    if tonumber(stageArr[#stageArr]) <= tonumber(info.advance) then
        index = #stageArr 
    end
    self:createStage(minX, 1 , ccp(0, 10))
    for i = 1, #stageArr do
        if i == #stageArr then
            self:createStage(tonumber(stageArr[i]), 1 , ccp(maxX, 10))
        else
            local posX = math.floor((maxX - minX) * i / #stageArr)
            self:createStage(tonumber(stageArr[i]), 1 , ccp(posX, 10))
            self:createStage(tonumber(stageArr[i]), 2 , ccp(posX, 40))
        end
        if tonumber(stageArr[i]) > tonumber(info.advance) and index == -1 then
            index = i - 1
        end
    end

    -- 获取对应buff值
    local value = 0
    if index > 0 then 
        value = buffValueArr[index]
    end

    local typeSpr = CCLoadSprite:createSprite(taskIcon .. ".png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", typeSpr, 60, true)
    self.ui.m_buffIconNode:addChild(typeSpr)
    self.ui.m_lblBuffDes:setString(getLang(taskDesc, tostring(value)))
    self.ui.m_desLabel2:setString(getLang(taskName, tostring(info.advance)))

    local scaleX = 0
    if index == 0 then
        local rangeNum = tonumber(stageArr[index + 1]) - 0
        scaleX = tonumber(info.advance) / (rangeNum * #stageArr)
    elseif index == #stageArr then
        scaleX = 1
        self.ui.m_lblTaskPNum7:setString(tostring(stageArr[#stageArr]))
    else
        local rangeNum = tonumber(stageArr[index + 1]) - tonumber(stageArr[index])
        scaleX = index / #stageArr + (tonumber(info.advance) - tonumber(stageArr[index]))/ (rangeNum * #stageArr)
    end
    self.ui.m_progress:setScaleX(scaleX)
end

function NationalWarPrepareTaskCell:createStage(num, edgeType, pos)
    if edgeType == 1 then --边缘
        self:createNum(num,pos)
    else -- 中间
        self:createLine(pos)
    end
end

function NationalWarPrepareTaskCell:createLine(pos)
    local line = CCLoadSprite:call("createSprite","line_white.png")
    line:setScaleY(16)
    line:setPosition(pos)
    self.ui.m_layerInfo:addChild(line)
end

function NationalWarPrepareTaskCell:createNum(num, pos)
    local label = CCLabelIF:call("create", "")
    label:call("setString",tostring(num))
    label:call("setFontSize",18)
    label:setPosition(pos)
    label:setColor(cc.c3b(222,222,222))
    self.ui.m_layerInfo:addChild(label);
end

function NationalWarPrepareTaskCell:onEnterFrame()
end

function NationalWarPrepareTaskCell:onEnter()
end

function NationalWarPrepareTaskCell:onExit()
end

return NationalWarPrepareTaskCell
