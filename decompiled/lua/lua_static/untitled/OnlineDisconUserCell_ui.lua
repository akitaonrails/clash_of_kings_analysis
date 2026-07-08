----------------------------
-- Author: Elex
-- Date: 2023-06-14 Wednesday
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
local OnlineDisconUserCell_ui = class("OnlineDisconUserCell_ui")

--#ui propertys


--#function
function OnlineDisconUserCell_ui:create(owner, viewType, paramTable)
	local ret = OnlineDisconUserCell_ui.new()
	CustomUtility:LoadUi("OnlineDisconUserCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnlineDisconUserCell_ui:initLang()
end

function OnlineDisconUserCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnlineDisconUserCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OnlineDisconUserCell_ui

