local HeroAwakenTrialBuffCell = class("HeroAwakenTrialBuffCell",
    function()
        return cc.Layer:create()
    end
)

HeroAwakenTrialBuffCell.__index = HeroAwakenTrialBuffCell

local colorType = {
    white=cc.c3b(249,243,227),
    gray=cc.c3b(147,147,147),
    green=cc.c3b(124,230,87),
}

function HeroAwakenTrialBuffCell:create()
    local ret = HeroAwakenTrialBuffCell.new()
	Drequire("game.hero.Awaken.Trial.HeroAwakenTrialBuffCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function HeroAwakenTrialBuffCell:initView()
    return true
end

function HeroAwakenTrialBuffCell:refreshCell(data, idx)
    local color = data.showGreen and cc.c3b(132,233,170) or cc.c3b(236,220,170)
    self.ui.m_lblTitle:setString(getLang("683515") .. idx)
    if data.dialog and data.dialog_num then
        local dtbl = string.split(data.dialog, "|")
        local ntbl = string.split(data.dialog_num, "|")
        local str = ""
        for k, v in ipairs(dtbl or {}) do
            str = string.format("%s%s\n", str, getLang(v, ntbl[k] or ""))
        end
        self.ui.m_lblDes:setString(str)
    end
    self.ui.m_lblTitle:setColor(color)
    self.ui.m_lblDes:setColor(color)
end

function HeroAwakenTrialBuffCell:getCellHeight()
    return self.ui.m_lblDes:getContentSize().height + 45
end

function HeroAwakenTrialBuffCell:onEnter()
  
end

function HeroAwakenTrialBuffCell:onExit()
    
end

return HeroAwakenTrialBuffCell
