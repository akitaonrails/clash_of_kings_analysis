
local FuMoBuffInfoCell = class("FuMoBuffInfoCell", function()
    return cc.Layer:create()
end)

function FuMoBuffInfoCell:create(title, content, color)
    local view = FuMoBuffInfoCell.new()
    Drequire("game.FuMo.FuMoBuffInfoCell_ui"):create(view, 0)
    view:initView(title, content, color)
    return view
end

function FuMoBuffInfoCell:initView(title, content, color)
	if title then
		self.ui.m_title:setString(title)
	end

	self.ui.m_content:setColor(color)
	self.ui.m_content:setString(content)
	if LocalController:call("getLanguageFileName") == "ar" then--阿拉伯语
		if title then
			self.ui.m_title:setString(content)
		end
		local color2 =  self.ui.m_title:getColor()
		self.ui.m_title:setColor(color)
		self.ui.m_content:setColor(color2)
		self.ui.m_content:setString(title)	
    end

end


function FuMoBuffInfoCell:create2(content, color)
    local view = FuMoBuffInfoCell.new()
    Drequire("game.FuMo.FuMoBuffInfoCell_ui"):create(view, 0)
    view:initView2(content, color)
    return view
end

function FuMoBuffInfoCell:initView2(content, color)
	self.ui.m_content:setContentSize(self.ui.m_content:getParent():getContentSize())
	self.ui.m_content:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	self.ui.m_content:setAnchorPoint(cc.p(0.5, 0.5))
	self.ui.m_content:setColor(color)
	self.ui.m_content:setString(content)
end

function FuMoBuffInfoCell:create3(content, color)
    local view = FuMoBuffInfoCell.new()
    Drequire("game.FuMo.FuMoBuffInfoCell_ui"):create(view, 0)
    view:initView3(content, color)
    return view
end

function FuMoBuffInfoCell:initView3(content, color)
	local p_size = self.ui.m_content:getParent():getContentSize()
	self.ui.m_content:setPositionX(p_size.width/2)
	self.ui.m_content:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	self.ui.m_content:setAnchorPoint(cc.p(0.5, 0.5))
	self.ui.m_content:setColor(color)
	self.ui.m_content:setString(content)
end

function FuMoBuffInfoCell:create4(content, color)
    local view = FuMoBuffInfoCell.new()
    Drequire("game.FuMo.FuMoBuffInfoCell_ui"):create(view, 0)
    view:initView4(content, color)
    return view
end

function FuMoBuffInfoCell:initView4(content, color)
	self.ui.m_content:setPositionX(25)
	self.ui.m_content:setColor(color)
	self.ui.m_content:setString(content)
end

return FuMoBuffInfoCell