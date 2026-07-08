----------------------------
-- Author: Elex
-- Date: 2022-01-12 Wednesday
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
local NA_MatchingView_ui = class("NA_MatchingView_ui")

--#ui propertys


--#function
function NA_MatchingView_ui:create(owner, viewType, paramTable)
	local ret = NA_MatchingView_ui.new()
	CustomUtility:LoadUi("NA_MatchingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_MatchingView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52376275")
	ButtonSmoker:setText(self.m_btnQuit, "138061")
end

function NA_MatchingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_MatchingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NA_MatchingView_ui:onClickBtnQuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnQuit", pSender, event)
end

return NA_MatchingView_ui

