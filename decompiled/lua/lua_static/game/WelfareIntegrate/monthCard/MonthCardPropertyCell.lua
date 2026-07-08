
local MonthCardPropertyCell = class("MonthCardPropertyCell", cc.Layer)

function MonthCardPropertyCell:create()
    local ret = MonthCardPropertyCell.new()
    require("game.WelfareIntegrate.monthCard.MonthCardPropertyCell_ui"):create(ret)
    return ret
end

function MonthCardPropertyCell:refreshCell(info , idx)
	dump(info,"MonthCardPropertyCell:refreshCell+++"..idx)
    if not info then return end
    self.ccbNodes = {}
    self.info = info

    if info.type == "1" then
        if atoi(info.level) <= atoi(info.curLv) then
            self.ui.m_numLabel:setColor(cc.c3b(255,255,255))
    		self.ui.m_propLabel:setColor(cc.c3b(132,233,170))
            self.ui.m_selectSprite:setVisible(true)
        else
            self.ui.m_numLabel:setColor(cc.c3b(147,147,147))
    		self.ui.m_propLabel:setColor(cc.c3b(147,147,147))
            self.ui.m_selectSprite:setVisible(false)
        end
    else
        if atoi(info.level) == atoi(info.curLv) then
            self.ui.m_numLabel:setColor(cc.c3b(255,255,255))
    		self.ui.m_propLabel:setColor(cc.c3b(132,233,170))
            self.ui.m_selectSprite:setVisible(true)
        else
            self.ui.m_numLabel:setColor(cc.c3b(147,147,147))
    		self.ui.m_propLabel:setColor(cc.c3b(147,147,147))
            self.ui.m_selectSprite:setVisible(false)
        end
    end
    self.ui.m_numLabel:setString(info.level)

    local pSlots = splitString(info.dialog, ";")
    if #pSlots > 0 then
        self.ui.m_propLabel:setString(getLang(pSlots[1], pSlots[2], pSlots[3], pSlots[4]))
    else
        self.ui.m_propLabel:setString("")
    end
end

return MonthCardPropertyCell