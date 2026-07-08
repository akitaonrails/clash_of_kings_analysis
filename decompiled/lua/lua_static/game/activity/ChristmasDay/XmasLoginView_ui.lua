----------------------------
-- Author: Elex
-- Date: 2018-12-11 Tuesday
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
local XmasLoginView_ui = class("XmasLoginView_ui")

--#ui propertys


--#function
function XmasLoginView_ui:create(owner, viewType, paramTable)
	local ret = XmasLoginView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("XmasLoginView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function XmasLoginView_ui:initLang()
end

function XmasLoginView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function XmasLoginView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return XmasLoginView_ui

