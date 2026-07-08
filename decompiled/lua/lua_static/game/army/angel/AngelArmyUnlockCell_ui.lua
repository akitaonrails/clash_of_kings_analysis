----------------------------
-- Author: Elex
-- Date: 2020-08-17 Monday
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
local AngelArmyUnlockCell_ui = class("AngelArmyUnlockCell_ui")

--#ui propertys


--#function
function AngelArmyUnlockCell_ui:create(owner, viewType, paramTable)
	local ret = AngelArmyUnlockCell_ui.new()
	CustomUtility:LoadUi("AngelArmyUnlockCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AngelArmyUnlockCell_ui:initLang()
	ButtonSmoker:setText(self.m_btn, "102153")
end

function AngelArmyUnlockCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AngelArmyUnlockCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AngelArmyUnlockCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return AngelArmyUnlockCell_ui

