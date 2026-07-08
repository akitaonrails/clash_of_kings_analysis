----------------------------
-- Author: Elex
-- Date: 2019-05-10 Friday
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
local ChapterRewardViewEx_ui = class("ChapterRewardViewEx_ui")

--#ui propertys


--#function
function ChapterRewardViewEx_ui:create(owner, viewType, paramTable)
	local ret = ChapterRewardViewEx_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("ChapterRewardViewEx.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterRewardViewEx_ui:initLang()
	LabelSmoker:setText(self.m_labelDes2, "9700465")
	LabelSmoker:setText(self.m_labelTitle, "168525")
	ButtonSmoker:setText(self.m_allAwardButton, "168526")
end

function ChapterRewardViewEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterRewardViewEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterRewardViewEx_ui:onAllAwardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllAwardButtonClick", pSender, event)
end

return ChapterRewardViewEx_ui

