local QueenWorldCupTaskListCell =class("QueenWorldCupTaskListCell",
    function()
        return cc.Layer:create()
    end
)

QueenWorldCupTaskListCell.__index = QueenWorldCupTaskListCell

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupTaskListCell:create(idx)
    local ret = QueenWorldCupTaskListCell.new()
    require("game.QueenWorldCup.QueenWorldCupTaskListCell_ui"):create(ret)
    return ret
end

function QueenWorldCupTaskListCell:refreshCell(info, idx)
    self.info = info
    local frameIcon = CCLoadSprite:call("loadResource", "girlCup_piao.png")
    if frameIcon then
        self.ui.m_sprIcon:setSpriteFrame(frameIcon)
    end
    self.ui.m_lblDes:setString((idx+1) .. "." .. getLang(info.dialogId))
    self.ui.m_lblNum:setString("x " .. info.getNum)
end

function QueenWorldCupTaskListCell:onEnter()
    
end

function QueenWorldCupTaskListCell:onExit()
    
end

return QueenWorldCupTaskListCell
