----------------------------
-- Author: Elex
-- Date: 2020-07-16 Thursday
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
local UIDataIcon_ui = class("UIDataIcon_ui")

--#ui propertys


--#function
function UIDataIcon_ui:create(owner, viewType, paramTable)
	local ret = UIDataIcon_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftUIDataIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UIDataIcon_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF19, "45000769")
end

function UIDataIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UIDataIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return UIDataIcon_ui

