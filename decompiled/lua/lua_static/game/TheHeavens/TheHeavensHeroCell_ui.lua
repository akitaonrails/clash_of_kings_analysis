----------------------------
-- Author: Elex
-- Date: 2020-09-10 Thursday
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
local TheHeavensHeroCell_ui = class("TheHeavensHeroCell_ui")

--#ui propertys


--#function
function TheHeavensHeroCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensHeroCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TheHeavensHeroCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensHeroCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBuffNum, "52027134")
	MarqueeSmoker:setText(self.m_lblBuffDes, "52027134")
end

function TheHeavensHeroCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensHeroCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensHeroCell_ui

