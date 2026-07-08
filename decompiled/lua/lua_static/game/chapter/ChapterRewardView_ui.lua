----------------------------
-- Author: Elex
-- Date: 2017-05-31 13:38:23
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
local ChapterRewardView_ui = class("ChapterRewardView_ui")

--#ui propertys


--#function
function ChapterRewardView_ui:create(owner, viewType)
	local ret = ChapterRewardView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("ChapterRewardView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterRewardView_ui:initLang()
end

function ChapterRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterRewardView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ChapterRewardView_ui:onAllAwardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllAwardButtonClick", pSender, event)
end

return ChapterRewardView_ui

