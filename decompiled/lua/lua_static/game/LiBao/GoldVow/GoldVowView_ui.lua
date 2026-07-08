----------------------------
-- Author: Elex
-- Date: 2017-07-07 Friday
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
local GoldVowView_ui = class("GoldVowView_ui")

--#ui propertys


--#function
function GoldVowView_ui:create(owner, viewType)
	local ret = GoldVowView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("GoldVowView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldVowView_ui:initLang()
end

function GoldVowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldVowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldVowView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function GoldVowView_ui:oninvestButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "oninvestButtonClick", pSender, event)
end

function GoldVowView_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

return GoldVowView_ui

