----------------------------
-- Author: Elex
-- Date: 2024-06-25 Tuesday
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
local SkyCityOrnamentFilterCheckBox_ui = class("SkyCityOrnamentFilterCheckBox_ui")

--#ui propertys


--#function
function SkyCityOrnamentFilterCheckBox_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentFilterCheckBox_ui.new()
	CustomUtility:LoadUi("SkyCityOrnamentFilterCheckBox.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentFilterCheckBox_ui:initLang()
end

function SkyCityOrnamentFilterCheckBox_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentFilterCheckBox_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentFilterCheckBox_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

return SkyCityOrnamentFilterCheckBox_ui

