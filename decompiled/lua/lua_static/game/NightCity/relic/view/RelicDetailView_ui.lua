----------------------------
-- Author: Elex
-- Date: 2022-05-26 Thursday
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
local RelicDetailView_ui = class("RelicDetailView_ui")

--#ui propertys


--#function
function RelicDetailView_ui:create(owner, viewType, paramTable)
	local ret = RelicDetailView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RelicDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RelicDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52376378")
end

function RelicDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RelicDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RelicDetailView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function RelicDetailView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function RelicDetailView_ui:onClickButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton", pSender, event)
end

function RelicDetailView_ui:onClickButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton2", pSender, event)
end

function RelicDetailView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function RelicDetailView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return RelicDetailView_ui

