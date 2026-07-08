local TheHeavensLvEffectCell = class("TheHeavensLvEffectCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensLvEffectCell.__index = TheHeavensLvEffectCell

local colorType = {
    white=cc.c3b(249,243,227),
    gray=cc.c3b(147,147,147),
    green=cc.c3b(124,230,87),
}

function TheHeavensLvEffectCell:create()
    local ret = TheHeavensLvEffectCell.new()
	Drequire("game.TheHeavens.TheHeavensLvEffectCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function TheHeavensLvEffectCell:initView()
    return true
end

function TheHeavensLvEffectCell:refreshCell(data, idx)
    self.ui.m_lbl1:setColor(colorType.white)
    self.ui.m_lbl2:setColor(colorType.white)
    if data.level then
        self.ui.m_lbl1:setString(getLang("102272", data.level))
        local paramValue = ""
        if data.paramType == "%" then
            paramValue = tostring(data.paramValue * 100) .. "%"
        else
            paramValue = data.paramValue
        end
       
        self.ui.m_lbl2:setString(table.concat({getLang(data.description), data.paramPlusMinus,paramValue}))
        
        self.ui.m_lbl1:setColor(atoi(data.level) <= data.curLevel and colorType.green or colorType.white)
        self.ui.m_lbl2:setColor(atoi(data.level) <= data.curLevel and colorType.green or colorType.white)
    end
end

function TheHeavensLvEffectCell:onEnter()
  
end

function TheHeavensLvEffectCell:onExit()
    
end

return TheHeavensLvEffectCell
