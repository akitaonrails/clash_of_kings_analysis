----------------------------
-- Author: Elex
-- Date: 2024-06-07 Friday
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
local SkyCityBagBoxInfoViewNew_ui = class("SkyCityBagBoxInfoViewNew_ui")

--#ui propertys


--#function
function SkyCityBagBoxInfoViewNew_ui:create(owner, viewType, paramTable)
	local ret = SkyCityBagBoxInfoViewNew_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("SkyCityBagBoxInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityBagBoxInfoViewNew_ui:initLang()
end

function SkyCityBagBoxInfoViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityBagBoxInfoViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityBagBoxInfoViewNew_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return SkyCityBagBoxInfoViewNew_ui

