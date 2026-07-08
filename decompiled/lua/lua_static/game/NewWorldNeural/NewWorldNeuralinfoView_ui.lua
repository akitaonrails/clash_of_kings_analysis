----------------------------
-- Author: Elex
-- Date: 2026-05-29 Friday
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
local NewWorldNeuralinfoView_ui = class("NewWorldNeuralinfoView_ui")

--#ui propertys


--#function
function NewWorldNeuralinfoView_ui:create(owner, viewType, paramTable)
	local ret = NewWorldNeuralinfoView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewWorldNeuralinfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewWorldNeuralinfoView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52793087")
end

function NewWorldNeuralinfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWorldNeuralinfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewWorldNeuralinfoView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function NewWorldNeuralinfoView_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function NewWorldNeuralinfoView_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

return NewWorldNeuralinfoView_ui

