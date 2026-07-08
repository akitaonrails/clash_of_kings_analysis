-- 手机号区域cell
local AssociationPhoneZoneCell = class("AssociationPhoneZoneCell",
	function()
		return cc.Layer:create()
	end
)

function AssociationPhoneZoneCell:create(data, idx)
	local cell = AssociationPhoneZoneCell.new()
	Drequire("game.association.AssociationPhoneZoneCell_ui"):create(cell)
	if cell:initView(data, idx) then
		return cell
	else
		return nil
	end
end

function AssociationPhoneZoneCell:initView(data, idx)
	self:setData(data, idx)
	return true
end

function AssociationPhoneZoneCell:setData(data, idx)
	self.data = data
	self.idx = idx
	self.ui.m_desLabel:setString(string.format("%s+%s", self.data.ct, self.data.ph))
	self.ui.m_sprBG1:setVisible(data.choose == 1)

	-- 国旗
	local banner = self.data.ct
	if banner == nil or banner == "" then
		banner = "UN"
	end
	banner = banner .. ".png"
	local cf = CCLoadSprite:call("getSF",banner)
	if nil ~= cf then
		self.ui.m_sprCountry:initWithSpriteFrame(cf)
	end

end

function AssociationPhoneZoneCell:cellTouchEnded(pTouch)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(tostring(self.idx)), "idx")
	dict:setObject(CCString:create(string.format("+%s", self.data.ph)), "ph")
	postNotification("MsgChoosePhoneZoonCell", dict)
end

function AssociationPhoneZoneCell:onEnter( ... )

end

function AssociationPhoneZoneCell:onExit( ... )

end

return AssociationPhoneZoneCell