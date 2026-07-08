----------------------------
-- Author: Elex
-- Date: 2018-08-09 Thursday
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
local MagicLuckDrawRewardHeroView_ui = class("MagicLuckDrawRewardHeroView_ui")

--#ui propertys


--#function
function MagicLuckDrawRewardHeroView_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawRewardHeroView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicLuckDrawRewardHeroView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicLuckDrawRewardHeroView_ui:initLang()
end

function MagicLuckDrawRewardHeroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawRewardHeroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicLuckDrawRewardHeroView_ui:onClickBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDraw", pSender, event)
end

function MagicLuckDrawRewardHeroView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return MagicLuckDrawRewardHeroView_ui

