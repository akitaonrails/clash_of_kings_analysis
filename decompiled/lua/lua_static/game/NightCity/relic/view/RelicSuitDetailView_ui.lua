----------------------------
-- Author: Elex
-- Date: 2022-05-10 Tuesday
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
local RelicSuitDetailView_ui = class("RelicSuitDetailView_ui")

--#ui propertys


--#function
function RelicSuitDetailView_ui:create(owner, viewType, paramTable)
	local ret = RelicSuitDetailView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RelicSuitDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RelicSuitDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52376378")
end

function RelicSuitDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RelicSuitDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RelicSuitDetailView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function RelicSuitDetailView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function RelicSuitDetailView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return RelicSuitDetailView_ui

