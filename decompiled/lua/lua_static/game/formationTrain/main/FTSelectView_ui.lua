----------------------------
-- Author: Elex
-- Date: 2020-06-15 Monday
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
local FTSelectView_ui = class("FTSelectView_ui")

--#ui propertys


--#function
function FTSelectView_ui:create(owner, viewType, paramTable)
	local ret = FTSelectView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTSelectView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "9711838")
	ButtonSmoker:setText(self.m_btnDone, "101731")
end

function FTSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTSelectView_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

function FTSelectView_ui:onClickDone(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDone", pSender, event)
end

function FTSelectView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return FTSelectView_ui

