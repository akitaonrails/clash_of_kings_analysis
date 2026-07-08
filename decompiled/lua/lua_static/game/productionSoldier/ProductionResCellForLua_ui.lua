----------------------------
-- Author: Elex
-- Date: 2018-04-02 Monday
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
local ProductionResCellForLua_ui = class("ProductionResCellForLua_ui")

--#ui propertys


--#function
function ProductionResCellForLua_ui:create(owner, viewType, paramTable)
	local ret = ProductionResCellForLua_ui.new()
	CustomUtility:LoadUi("ProductionResCellForLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ProductionResCellForLua_ui:initLang()
end

function ProductionResCellForLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ProductionResCellForLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ProductionResCellForLua_ui

