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
local MagicBookSkillCell_ui = class("MagicBookSkillCell_ui")

--#ui propertys


--#function
function MagicBookSkillCell_ui:create(owner, viewType, paramTable)
	local ret = MagicBookSkillCell_ui.new()
	CustomUtility:LoadUi("MagicBookSkillCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicBookSkillCell_ui:initLang()
end

function MagicBookSkillCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicBookSkillCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicBookSkillCell_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function MagicBookSkillCell_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

return MagicBookSkillCell_ui

