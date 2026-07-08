----------------------------
-- Author: Elex
-- Date: 2021-04-23 Friday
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
local NotRacingView_ui = class("NotRacingView_ui")

--#ui propertys


--#function
function NotRacingView_ui:create(owner, viewType, paramTable)
	local ret = NotRacingView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NotRacingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NotRacingView_ui:initLang()
end

function NotRacingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NotRacingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NotRacingView_ui:onBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxClick", pSender, event)
end

function NotRacingView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

function NotRacingView_ui:onClickSeasonReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSeasonReward", pSender, event)
end

function NotRacingView_ui:onClickFightLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFightLevel", pSender, event)
end

function NotRacingView_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

return NotRacingView_ui

