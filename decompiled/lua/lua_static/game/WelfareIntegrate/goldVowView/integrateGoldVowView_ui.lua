----------------------------
-- Author: Elex
-- Date: 2019-01-04 Friday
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
local integrateGoldVowView_ui = class("integrateGoldVowView_ui")

--#ui propertys


--#function
function integrateGoldVowView_ui:create(owner, viewType, paramTable)
	local ret = integrateGoldVowView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("integrateGoldVowView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateGoldVowView_ui:initLang()
end

function integrateGoldVowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGoldVowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateGoldVowView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function integrateGoldVowView_ui:oninvestButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "oninvestButtonClick", pSender, event)
end

function integrateGoldVowView_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

return integrateGoldVowView_ui

