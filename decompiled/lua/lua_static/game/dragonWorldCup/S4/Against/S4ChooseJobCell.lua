-- 禁选职业cell
local S4ChooseJobCell = class("S4ChooseJobCell",
	function()
		return cc.Layer:create()
	end
)

function S4ChooseJobCell:create(data, idx)
	local cell = S4ChooseJobCell.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChooseJobCell_ui"):create(cell)
	if cell:initView(data, idx) then
		return cell
	else
		return nil
	end
end

function S4ChooseJobCell:initView(data, idx)
	self:setData(data, idx)
	return true
end

function S4ChooseJobCell:setData(data, idx)
	self.data = data
	self.banIdx = 0
	self.idx = idx + 1
	local str = string.format("%s", getLang(self.data.des))
	if data.isBan then
		self.banIdx = self.idx
		str = string.format("%s(%s)", getLang(self.data.des), getLang("52133118"))
	end
	if data.isJob then
		str = string.format("%s(%s)", getLang(self.data.des), getLang("52133119"))
	end
	self.ui.m_desLabel:setString(str)
	self.ui.m_sprBG1:setVisible(data.isChoose)
end

function S4ChooseJobCell:cellTouchEnded(pTouch)
	if self.banIdx > 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52133131", getLang(self.data.des)))
	else
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(tostring(self.idx)), "idx")
		postNotification("MsgChooseJobCell", dict)
		postNotification("MsgHideChooseJobNode")
	end
end

function S4ChooseJobCell:onEnter( ... )

end

function S4ChooseJobCell:onExit( ... )

end

return S4ChooseJobCell