----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local HeroLuckdrawRewardPoolCell_ui = class("HeroLuckdrawRewardPoolCell_ui")

--#ui propertys


--#function
function HeroLuckdrawRewardPoolCell_ui:create(owner, viewType, paramTable)
	local ret = HeroLuckdrawRewardPoolCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroLuckdrawRewardPoolCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroLuckdrawRewardPoolCell_ui:initLang()
end

function HeroLuckdrawRewardPoolCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckdrawRewardPoolCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroLuckdrawRewardPoolCell_ui:onClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick1", pSender, event)
end

function HeroLuckdrawRewardPoolCell_ui:onClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick2", pSender, event)
end

function HeroLuckdrawRewardPoolCell_ui:onClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick3", pSender, event)
end

return HeroLuckdrawRewardPoolCell_ui

