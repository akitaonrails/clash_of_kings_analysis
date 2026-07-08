----------------------------
-- Author: Elex
-- Date: 2019-12-10 Tuesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local SexAreaSettingCell_ui = class("SexAreaSettingCell_ui")

--#ui propertys


--#function
function SexAreaSettingCell_ui:create(owner, viewType, paramTable)
	local ret = SexAreaSettingCell_ui.new()
	CustomUtility:LoadUi("SexAreaSettingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SexAreaSettingCell_ui:initLang()
	LabelSmoker:setText(self.m_setDesc, "670017")
end

function SexAreaSettingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SexAreaSettingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SexAreaSettingCell_ui:onClickSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetting", pSender, event)
end

return SexAreaSettingCell_ui

