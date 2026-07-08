local HolyLandTipsCell = class("HolyLandTipsCell", cc.Node)

function HolyLandTipsCell:ctor(icon, title, content, showTime)
    Drequire("game.holyland.ui.HolyLandStageTipsCell_ui"):create(self, 0)
    if icon then
        self.ui.m_icon:setSpriteFrame(icon)
    end

    if not string.isNilOrEmpty(title) then
        self.ui.m_stageName:setString(title)
    end

    self.ui.m_pContentLabel:setString(content)

    if showTime > 0 then
        local function timeout()
            self:removeFromParent()
        end
        runTimeDelayFunc(self, timeout, showTime)
	end
end

return HolyLandTipsCell