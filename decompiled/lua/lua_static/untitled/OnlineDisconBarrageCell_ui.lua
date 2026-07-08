----------------------------
-- Author: Elex
-- Date: 2023-06-26 Monday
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
local OnlineDisconBarrageCell_ui = class("OnlineDisconBarrageCell_ui")

--#ui propertys


--#function
function OnlineDisconBarrageCell_ui:create(owner, viewType, paramTable)
	local ret = OnlineDisconBarrageCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OnlineDisconBarrageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnlineDisconBarrageCell_ui:initLang()
end

function OnlineDisconBarrageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnlineDisconBarrageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OnlineDisconBarrageCell_ui

