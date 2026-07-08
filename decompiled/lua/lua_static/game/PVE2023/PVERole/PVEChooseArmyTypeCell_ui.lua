----------------------------
-- Author: Elex
-- Date: 2023-07-20 Thursday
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
local PVEChooseArmyTypeCell_ui = class("PVEChooseArmyTypeCell_ui")

--#ui propertys


--#function
function PVEChooseArmyTypeCell_ui:create(owner, viewType, paramTable)
	local ret = PVEChooseArmyTypeCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEChooseArmyTypeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEChooseArmyTypeCell_ui:initLang()
	LabelSmoker:setText(self.m_perText, "52630193")
end

function PVEChooseArmyTypeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEChooseArmyTypeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEChooseArmyTypeCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

return PVEChooseArmyTypeCell_ui

