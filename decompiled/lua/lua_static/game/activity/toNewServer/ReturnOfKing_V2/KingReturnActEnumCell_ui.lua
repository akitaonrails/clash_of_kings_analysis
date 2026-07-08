----------------------------
-- Author: Elex
-- Date: 2019-03-20 Wednesday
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
local KingReturnActEnumCell_ui = class("KingReturnActEnumCell_ui")

--#ui propertys


--#function
function KingReturnActEnumCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnActEnumCell_ui.new()
	CustomUtility:LoadUi("KingReturnActEnumCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnActEnumCell_ui:initLang()
end

function KingReturnActEnumCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnActEnumCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingReturnActEnumCell_ui

