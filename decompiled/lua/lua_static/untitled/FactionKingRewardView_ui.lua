----------------------------
-- Author: Elex
-- Date: 2023-09-01 Friday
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
local FactionKingRewardView_ui = class("FactionKingRewardView_ui")

--#ui propertys


--#function
function FactionKingRewardView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingRewardView_ui:initLang()
end

function FactionKingRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingRewardView_ui:onClickTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTips", pSender, event)
end

function FactionKingRewardView_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

return FactionKingRewardView_ui

