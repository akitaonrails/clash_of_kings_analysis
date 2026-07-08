local SexAreaSettingCell = class("SexAreaSettingCell",
    function()
        return cc.Layer:create()
    end
)
SexAreaSettingCell.__index = SexAreaSettingCell

local SettingType = {
    SettingType_Chat = 1,           --是否在聊天显示性别地区
    SettingType_Info = 2,           --是否在领主详情、排行榜等显示性别地区
}

local ConfigData = {
    [SettingType.SettingType_Chat] = "666104",
    [SettingType.SettingType_Info] = "666105"
}

function SexAreaSettingCell:create(idx)
    local ret = SexAreaSettingCell.new()
    Drequire("game.role.SexAreaSettingCell_ui"):create(ret)
    ret:initView()
    return ret
end

function SexAreaSettingCell:initView()
end

function SexAreaSettingCell:refreshCell(info , idx)
	self._settingType = info.settingType
	self._parentView = info.parentView

	self.ui.m_setDesc:setString(getLang(ConfigData[self._settingType]))
	self._isOn = info.isOn
	self:refreshSwitch()
end

function SexAreaSettingCell:onClickSetting()
	self._isOn = not self._isOn
	self._parentView:setChangedSetting(self._settingType, self._isOn)

	self:refreshSwitch()
end

function SexAreaSettingCell:refreshSwitch()
	if self._isOn then
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtnBg, false)
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn1, false)
		self.ui.m_touchBtn1:setPositionX(29)
		self.ui.m_touchBtn:setPositionX(29)
	else
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtnBg, true)
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn1, true)
		self.ui.m_touchBtn1:setPositionX(-29)
		self.ui.m_touchBtn:setPositionX(-29)
	end
end

return SexAreaSettingCell