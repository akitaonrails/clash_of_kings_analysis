----------------------------
-- Author: Elex
-- Date: 2019-07-23 Tuesday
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
local LiBaoCommonIcon_ui = class("LiBaoCommonIcon_ui")

--#ui propertys


--#function
function LiBaoCommonIcon_ui:create(owner, viewType, paramTable)
	local ret = LiBaoCommonIcon_ui.new()
	CustomUtility:LoadUi("LiBaoCommonIconNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LiBaoCommonIcon_ui:initLang()
end

function LiBaoCommonIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LiBaoCommonIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LiBaoCommonIcon_ui

