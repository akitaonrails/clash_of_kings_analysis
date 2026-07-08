----------------------------
-- Author: Elex
-- Date: 2019-03-04 Monday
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
local CivilizationTimeLimitedInfoCell_ui = class("CivilizationTimeLimitedInfoCell_ui")

--#ui propertys


--#function
function CivilizationTimeLimitedInfoCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationTimeLimitedInfoCell_ui.new()
	CustomUtility:LoadUi("CivilizationTimeLimitedInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationTimeLimitedInfoCell_ui:initLang()
	LabelSmoker:setText(self.m_btnLabel, "4514023")
end

function CivilizationTimeLimitedInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationTimeLimitedInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationTimeLimitedInfoCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return CivilizationTimeLimitedInfoCell_ui

