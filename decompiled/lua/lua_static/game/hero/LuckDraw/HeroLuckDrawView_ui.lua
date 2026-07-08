----------------------------
-- Author: Elex
-- Date: 2021-01-21 Thursday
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
local HeroLuckDrawView_ui = class("HeroLuckDrawView_ui")

--#ui propertys


--#function
function HeroLuckDrawView_ui:create(owner, viewType, paramTable)
	local ret = HeroLuckDrawView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroLuckDrawView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroLuckDrawView_ui:initLang()
end

function HeroLuckDrawView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckDrawView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroLuckDrawView_ui:onClickBtnNormal1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormal1", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnNormal10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormal10", pSender, event)
end

function HeroLuckDrawView_ui:onClickGoActivityNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoActivityNormal", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHelp", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnNormalRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormalRewardPool", pSender, event)
end

function HeroLuckDrawView_ui:onClickInfo1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo1", pSender, event)
end

function HeroLuckDrawView_ui:onClickInfo1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo1", pSender, event)
end

function HeroLuckDrawView_ui:onClickHeroList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroList", pSender, event)
end

function HeroLuckDrawView_ui:onClickHeroPointsRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroPointsRank", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnAdNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdNormal", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnSenior1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSenior1", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnSenior10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSenior10", pSender, event)
end

function HeroLuckDrawView_ui:onClickGoActivity(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoActivity", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnSeniorRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSeniorRewardPool", pSender, event)
end

function HeroLuckDrawView_ui:onClickInfo2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo2", pSender, event)
end

function HeroLuckDrawView_ui:onClickInfo2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo2", pSender, event)
end

function HeroLuckDrawView_ui:onClickBtnAdSenior(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdSenior", pSender, event)
end

return HeroLuckDrawView_ui

