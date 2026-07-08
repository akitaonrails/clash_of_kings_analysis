----------------------------
-- Author: Elex
-- Date: 2025-12-29 Monday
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
local FestivalLanternView_ui = class("FestivalLanternView_ui")

--#ui propertys


--#function
function FestivalLanternView_ui:create(owner, viewType, paramTable)
	local ret = FestivalLanternView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalLanternView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalLanternView_ui:initLang()
	LabelSmoker:setText(self.m_lblNum2, "52665590")
end

function FestivalLanternView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLanternView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalLanternView_ui:onClickBtnThrow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnThrow", pSender, event)
end

function FestivalLanternView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function FestivalLanternView_ui:onSkipAnim(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkipAnim", pSender, event)
end

function FestivalLanternView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function FestivalLanternView_ui:onPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClick", pSender, event)
end

return FestivalLanternView_ui

