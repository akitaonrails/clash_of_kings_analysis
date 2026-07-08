----------------------------
-- Author: Elex
-- Date: 2025-06-23 Monday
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
local ArmsDrilDailyRewardlView_ui = class("ArmsDrilDailyRewardlView_ui")

--#ui propertys


--#function
function ArmsDrilDailyRewardlView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrilDailyRewardlView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArmsDrilDailyRewardlView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrilDailyRewardlView_ui:initLang()
end

function ArmsDrilDailyRewardlView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrilDailyRewardlView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrilDailyRewardlView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function ArmsDrilDailyRewardlView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return ArmsDrilDailyRewardlView_ui

