----------------------------
-- Author: Elex
-- Date: 2020-10-29 Thursday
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
local DragonBattleS8ChooseGroupCell_ui = class("DragonBattleS8ChooseGroupCell_ui")

--#ui propertys


--#function
function DragonBattleS8ChooseGroupCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChooseGroupCell_ui.new()
	CustomUtility:LoadUi("DragonBattleS8ChooseGroupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChooseGroupCell_ui:initLang()
end

function DragonBattleS8ChooseGroupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChooseGroupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChooseGroupCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

return DragonBattleS8ChooseGroupCell_ui

