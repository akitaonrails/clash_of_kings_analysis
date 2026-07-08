----------------------------
-- Author: Elex
-- Date: 2020-05-21 Thursday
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
local CivilizationSkinItemCell_ui = class("CivilizationSkinItemCell_ui")

--#ui propertys


--#function
function CivilizationSkinItemCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationSkinItemCell_ui.new()
	CustomUtility:LoadUi("CivilizationSkinItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationSkinItemCell_ui:initLang()
	LabelSmoker:setText(self.m_lbl1, "623557")
	LabelSmoker:setText(self.m_lbl2, "623558")
	ButtonSmoker:setText(self.m_btnUse, "102137")
	ButtonSmoker:setText(self.m_btnGo, "681785")
end

function CivilizationSkinItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationSkinItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationSkinItemCell_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function CivilizationSkinItemCell_ui:onClickUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUse", pSender, event)
end

function CivilizationSkinItemCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return CivilizationSkinItemCell_ui

