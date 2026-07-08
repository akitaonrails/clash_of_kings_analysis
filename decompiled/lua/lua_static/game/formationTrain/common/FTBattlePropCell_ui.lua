----------------------------
-- Author: Elex
-- Date: 2020-02-17 Monday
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
local FTBattlePropCell_ui = class("FTBattlePropCell_ui")

--#ui propertys


--#function
function FTBattlePropCell_ui:create(owner, viewType, paramTable)
	local ret = FTBattlePropCell_ui.new()
	CustomUtility:LoadUi("FTBattlePropCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTBattlePropCell_ui:initLang()
end

function FTBattlePropCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTBattlePropCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTBattlePropCell_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return FTBattlePropCell_ui

