----------------------------
-- Author: Elex
-- Date: 2025-08-27 Wednesday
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
local HolyLandRankRewardPreview_ui = class("HolyLandRankRewardPreview_ui")

--#ui propertys


--#function
function HolyLandRankRewardPreview_ui:create(owner, viewType, paramTable)
	local ret = HolyLandRankRewardPreview_ui.new()
	CustomUtility:LoadUi("HolyLandRankRewardPreview.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandRankRewardPreview_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandRankRewardPreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandRankRewardPreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandRankRewardPreview_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HolyLandRankRewardPreview_ui

