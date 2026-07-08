----------------------------
-- Author: Elex
-- Date: 2019-07-03 Wednesday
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
local NationalWarAlterOccupyInfoCell_ui = class("NationalWarAlterOccupyInfoCell_ui")

--#ui propertys


--#function
function NationalWarAlterOccupyInfoCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarAlterOccupyInfoCell_ui.new()
	CustomUtility:LoadUi("NationalWarAlterOccupyInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarAlterOccupyInfoCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBtn, "115018")
end

function NationalWarAlterOccupyInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarAlterOccupyInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarAlterOccupyInfoCell_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return NationalWarAlterOccupyInfoCell_ui

