
local WatchTowerSettingCasleLvCell = class("WatchTowerSettingCasleLvCell",
	function()
		return cc.Layer:create()
	end
)

function WatchTowerSettingCasleLvCell:create(data, idx)
	local cell = WatchTowerSettingCasleLvCell.new()
	Drequire("game.watchTower.WatchTowerSettingCasleLvCell_ui"):create(cell)
	if cell:initView(data, idx) then
		return cell
	else
		return nil
	end
end

function WatchTowerSettingCasleLvCell:initView(data, idx)
	self:setData(data, idx)
	return true
end

function WatchTowerSettingCasleLvCell:setData(data, idx)
	self.data = data
	self.idx = idx+1
	self.ui.m_desLabel:setString(self.data.name)
	self.ui.m_sprBG1:setVisible(self.data.isChoose == 1)
end

function WatchTowerSettingCasleLvCell:cellTouchEnded(pTouch)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(tostring(self.idx)), "idx")
	dict:setObject(CCString:create(tostring(self.data.lv)), "lv")
	dict:setObject(CCString:create(tostring(self.data.name)), "name")
	postNotification("MsgChooseWatchTowerSettingCasleLvCell", dict)
end

function WatchTowerSettingCasleLvCell:onEnter( ... )

end

function WatchTowerSettingCasleLvCell:onExit( ... )

end

return WatchTowerSettingCasleLvCell