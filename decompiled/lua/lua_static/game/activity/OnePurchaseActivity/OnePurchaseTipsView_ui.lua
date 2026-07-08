----------------------------
-- Author: Elex
-- Date: 2017-09-06 20:41:51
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
local OnePurchaseTipsView_ui = class("OnePurchaseTipsView_ui")

--#ui propertys


--#function
function OnePurchaseTipsView_ui:create(owner, viewType)
	local ret = OnePurchaseTipsView_ui.new()
	CustomUtility:LoadUi("OnePurchaseTipsView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnePurchaseTipsView_ui:initLang()
end

function OnePurchaseTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnePurchaseTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OnePurchaseTipsView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return OnePurchaseTipsView_ui

