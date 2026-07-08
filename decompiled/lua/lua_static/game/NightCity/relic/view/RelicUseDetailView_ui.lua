----------------------------
-- Author: Elex
-- Date: 2022-03-17 Thursday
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
local RelicUseDetailView_ui = class("RelicUseDetailView_ui")

--#ui propertys


--#function
function RelicUseDetailView_ui:create(owner, viewType, paramTable)
	local ret = RelicUseDetailView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("RelicUseDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RelicUseDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52376404")
end

function RelicUseDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RelicUseDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RelicUseDetailView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function RelicUseDetailView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function RelicUseDetailView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return RelicUseDetailView_ui

