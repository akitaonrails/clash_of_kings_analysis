----------------------------
-- Author: Elex
-- Date: 2021-03-01 Monday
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
local MagicIndexSkillCell_ui = class("MagicIndexSkillCell_ui")

--#ui propertys


--#function
function MagicIndexSkillCell_ui:create(owner, viewType, paramTable)
	local ret = MagicIndexSkillCell_ui.new()
	CustomUtility:LoadUi("MagicIndexSkillCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicIndexSkillCell_ui:initLang()
end

function MagicIndexSkillCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicIndexSkillCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicIndexSkillCell_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return MagicIndexSkillCell_ui

