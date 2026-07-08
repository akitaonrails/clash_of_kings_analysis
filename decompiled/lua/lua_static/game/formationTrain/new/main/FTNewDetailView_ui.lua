----------------------------
-- Author: Elex
-- Date: 2020-12-21 Monday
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
local FTNewDetailView_ui = class("FTNewDetailView_ui")

--#ui propertys


--#function
function FTNewDetailView_ui:create(owner, viewType, paramTable)
	local ret = FTNewDetailView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
end

function FTNewDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewDetailView_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

function FTNewDetailView_ui:onClickCollect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCollect", pSender, event)
end

function FTNewDetailView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function FTNewDetailView_ui:onClickButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton", pSender, event)
end

function FTNewDetailView_ui:onClickButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton", pSender, event)
end

function FTNewDetailView_ui:onClickButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton", pSender, event)
end

function FTNewDetailView_ui:onClickButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton", pSender, event)
end

function FTNewDetailView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function FTNewDetailView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return FTNewDetailView_ui

