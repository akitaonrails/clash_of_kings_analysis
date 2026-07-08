local DragonBattleNewObRecordCell2 = class("DragonBattleNewObRecordCell2",
    function()
        return cc.Layer:create()
    end
)

function DragonBattleNewObRecordCell2:create(param)
    local view = DragonBattleNewObRecordCell2.new()
    Drequire("game.dragonBattle.DragonBattleReportCell2_ui"):create(view, 1)
    if view:initNode(param) then
        return view
    end
end

function DragonBattleNewObRecordCell2:initNode(param)
    self:setData(param)
    return true
end

function DragonBattleNewObRecordCell2:setData(param)
    self.param = param

    local strTime = format_time(param.createSecond)
    self.ui.m_timeLabel:setString(strTime)
    
    self.id = tonumber(param.id)

    local isWin = (param.win == "1")
    local abbr = isWin and param.atkAbbr or param.defAbbr
    local dialog = isWin and "5200280" or "5200281"
    local color = (param.camp == "0" and isWin) and cc.c3b(222, 52, 35) or cc.c3b(69, 194, 225)

    --5200307={0}获得{1}积分
    local score = 0
    if tonumber(param.pointType) == 34 then
        dialog = "5200307"
        color = (param.camp == "0") and cc.c3b(222, 52, 35) or cc.c3b(69, 194, 225)
        abbr = param.abbr
        score = param.score
    end


    self.ui.m_result:setString(getLang(dialog, abbr, score))
    self.ui.m_result:setColor(color)
end

function DragonBattleNewObRecordCell2:onEnter()
    -- body
end

function DragonBattleNewObRecordCell2:onExit()
    -- body
end


return DragonBattleNewObRecordCell2