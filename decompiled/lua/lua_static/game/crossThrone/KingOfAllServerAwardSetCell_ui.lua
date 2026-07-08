----------------------------
-- Author: Elex
-- Date: 2017-09-04 10:47:01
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
local KingOfAllServerAwardSetCell_ui = class("KingOfAllServerAwardSetCell_ui")

--#ui propertys


--#function
function KingOfAllServerAwardSetCell_ui:create(owner, viewType)
	local ret = KingOfAllServerAwardSetCell_ui.new()
	CustomUtility:LoadUi("KingOfAllServerAwardSetCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerAwardSetCell_ui:initLang()
end

function KingOfAllServerAwardSetCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerAwardSetCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingOfAllServerAwardSetCell_ui

