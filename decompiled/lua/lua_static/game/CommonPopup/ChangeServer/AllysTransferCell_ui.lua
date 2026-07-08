----------------------------
-- Author: Elex
-- Date: 2019-06-26 Wednesday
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
local AllysTransferCell_ui = class("AllysTransferCell_ui")

--#ui propertys


--#function
function AllysTransferCell_ui:create(owner, viewType, paramTable)
	local ret = AllysTransferCell_ui.new()
	CustomUtility:LoadUi("AllysTransferCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllysTransferCell_ui:initLang()
end

function AllysTransferCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllysTransferCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllysTransferCell_ui

