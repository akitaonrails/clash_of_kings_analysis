--[[
	英雄图鉴信息单元格
	2018.5.3	Awen
]] --


local HeroBuffInfoCell = class("HeroBuffInfoCell", function()
    return cc.Layer:create()
end)

function HeroBuffInfoCell:create(title, content, color)
    local view = HeroBuffInfoCell.new()
    Drequire("game.hero.NewUI_v2.HeroBuffInfoCell_ui"):create(view, 0)
    view:initView(title, content, color)
    return view
end

function HeroBuffInfoCell:initView(title, content, color)
	if title then
		self.ui.m_title:setString(title)
	end

	self.ui.m_content:setColor(color)
	self.ui.m_content:setString(content)
end


function HeroBuffInfoCell:create2(content, color)
    local view = HeroBuffInfoCell.new()
    Drequire("game.hero.NewUI_v2.HeroBuffInfoCell_ui"):create(view, 0)
    view:initView2(content, color)
    return view
end

function HeroBuffInfoCell:initView2(content, color)
	self.ui.m_content:setContentSize(self.ui.m_content:getParent():getContentSize())
	self.ui.m_content:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	self.ui.m_content:setAnchorPoint(cc.p(0.5, 0.5))
	self.ui.m_content:setColor(color)
	self.ui.m_content:setString(content)
end

return HeroBuffInfoCell