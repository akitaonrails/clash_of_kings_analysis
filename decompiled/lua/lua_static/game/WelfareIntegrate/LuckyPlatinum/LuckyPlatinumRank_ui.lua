----------------------------
-- Author: Elex
-- Date: 2022-03-01 Tuesday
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
local LuckyPlatinumRank_ui = class("LuckyPlatinumRank_ui")

--#ui propertys


--#function
function LuckyPlatinumRank_ui:create(owner, viewType, paramTable)
	local ret = LuckyPlatinumRank_ui.new()
	CustomUtility:LoadUi("LuckyPlatinumRank.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyPlatinumRank_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "160694")
end

function LuckyPlatinumRank_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyPlatinumRank_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyPlatinumRank_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return LuckyPlatinumRank_ui

