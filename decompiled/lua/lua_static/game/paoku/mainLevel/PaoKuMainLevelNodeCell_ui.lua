----------------------------
-- Author: Elex
-- Date: 2026-06-22 Monday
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
local PaoKuMainLevelNodeCell_ui = class("PaoKuMainLevelNodeCell_ui")

--#ui propertys


--#function
function PaoKuMainLevelNodeCell_ui:create(owner, viewType, paramTable)
	local ret = PaoKuMainLevelNodeCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuMainLevelNodeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuMainLevelNodeCell_ui:initLang()
end

function PaoKuMainLevelNodeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuMainLevelNodeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuMainLevelNodeCell_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

return PaoKuMainLevelNodeCell_ui

