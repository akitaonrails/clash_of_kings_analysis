----------------------------
-- Author: Elex
-- Date: 2024-03-20 Wednesday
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
local SkyCityOrnamentFilterLayer_ui = class("SkyCityOrnamentFilterLayer_ui")

--#ui propertys


--#function
function SkyCityOrnamentFilterLayer_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentFilterLayer_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityOrnamentFilterLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentFilterLayer_ui:initLang()
end

function SkyCityOrnamentFilterLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentFilterLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentFilterLayer_ui:onBgClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBgClick", pSender, event)
end

function SkyCityOrnamentFilterLayer_ui:onOkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkClick", pSender, event)
end

return SkyCityOrnamentFilterLayer_ui

