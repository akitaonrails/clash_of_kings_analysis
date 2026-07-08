----------------------------
-- Author: Elex
-- Date: 2020-07-29 Wednesday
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
local KingRightsExchangeCell_ui = class("KingRightsExchangeCell_ui")

--#ui propertys


--#function
function KingRightsExchangeCell_ui:create(owner, viewType, paramTable)
	local ret = KingRightsExchangeCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("KingRightsExchangeCell_lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRightsExchangeCell_ui:initLang()
end

function KingRightsExchangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRightsExchangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingRightsExchangeCell_ui

