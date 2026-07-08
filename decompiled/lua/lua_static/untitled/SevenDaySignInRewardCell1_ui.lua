----------------------------
-- Author: Elex
-- Date: 2026-06-03 Wednesday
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
local SevenDaySignInRewardCell1_ui = class("SevenDaySignInRewardCell1_ui")

--#ui propertys


--#function
function SevenDaySignInRewardCell1_ui:create(owner, viewType, paramTable)
	local ret = SevenDaySignInRewardCell1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SevenDaySignInRewardCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDaySignInRewardCell1_ui:initLang()
end

function SevenDaySignInRewardCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDaySignInRewardCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDaySignInRewardCell1_ui:onButtonReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonReward", pSender, event)
end

return SevenDaySignInRewardCell1_ui

