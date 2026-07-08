----------------------------
-- Author: Elex
-- Date: 2021-05-08 Saturday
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
local FestivalActWebView_ui = class("FestivalActWebView_ui")

--#ui propertys


--#function
function FestivalActWebView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWebView_ui.new()
	CustomUtility:LoadUi("FestivalActWebView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWebView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF3, "149907")
end

function FestivalActWebView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWebView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWebView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return FestivalActWebView_ui

