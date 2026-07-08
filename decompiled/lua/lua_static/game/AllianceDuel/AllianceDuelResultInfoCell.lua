local AllianceDuelResultInfoCell =class("AllianceDuelResultInfoCell",
    function()
        return cc.Layer:create()
    end
)

AllianceDuelResultInfoCell.__index = AllianceDuelResultInfoCell

local adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()

function AllianceDuelResultInfoCell:create(idx)
    local ret = AllianceDuelResultInfoCell.new()
    require("game.AllianceDuel.AllianceDuelResultInfoCell_ui"):create(ret)
    return ret
end

function AllianceDuelResultInfoCell:refreshCell(info, idx)
    self.info = info
    local txt = {"623942", "623943", "623944", "623945"}
    self.ui.m_lblTitle:setString(getLang(txt[info.type]))
        
    self.ui.m_lblNum1:setString(info.lnum)
    self.ui.m_lblNum2:setString(info.rnum)
    self.ui.m_progress1:setScaleX(math.min(1, tonumber(info.lnum)/info.maxNum))
    self.ui.m_progress2:setScaleX(math.min(1, tonumber(info.rnum)/info.maxNum))
end

function AllianceDuelResultInfoCell:onEnterFrame()

end

function AllianceDuelResultInfoCell:onEnter()
    
end

function AllianceDuelResultInfoCell:onExit()
    
end

return AllianceDuelResultInfoCell
