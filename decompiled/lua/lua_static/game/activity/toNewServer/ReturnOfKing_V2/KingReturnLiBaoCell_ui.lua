----------------------------
-- Author: Elex
-- Date: 2018-11-08 Thursday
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
local KingReturnLiBaoCell_ui = class("KingReturnLiBaoCell_ui")

--#ui propertys


--#function
function KingReturnLiBaoCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLiBaoCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("KingReturnLiBaoShowCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnLiBaoCell_ui:initLang()
end

function KingReturnLiBaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLiBaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingReturnLiBaoCell_ui

