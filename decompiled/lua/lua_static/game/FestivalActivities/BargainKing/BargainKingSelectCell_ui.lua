----------------------------
-- Author: Elex
-- Date: 2021-06-08 Tuesday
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
local BargainKingSelectCell_ui = class("BargainKingSelectCell_ui")

--#ui propertys


--#function
function BargainKingSelectCell_ui:create(owner, viewType, paramTable)
	local ret = BargainKingSelectCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("BargainKingSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BargainKingSelectCell_ui:initLang()
	LabelSmoker:setText(self.m_orginDesc, "52045231")
	LabelSmoker:setText(self.m_minDesc, "52045232")
	ButtonSmoker:setText(self.m_selButton, "52045238")
end

function BargainKingSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BargainKingSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BargainKingSelectCell_ui:onSelectButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectButtonClick", pSender, event)
end

return BargainKingSelectCell_ui

