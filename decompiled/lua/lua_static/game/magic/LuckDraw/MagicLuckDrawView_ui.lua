----------------------------
-- Author: Elex
-- Date: 2021-03-10 Wednesday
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
local MagicLuckDrawView_ui = class("MagicLuckDrawView_ui")

--#ui propertys


--#function
function MagicLuckDrawView_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicLuckDrawView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicLuckDrawView_ui:initLang()
end

function MagicLuckDrawView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicLuckDrawView_ui:onClickBtnNormal1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormal1", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnNormal10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormal10", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnNormalRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormalRewardPool", pSender, event)
end

function MagicLuckDrawView_ui:onClickInfo1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo1", pSender, event)
end

function MagicLuckDrawView_ui:onClickHeroList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroList", pSender, event)
end

function MagicLuckDrawView_ui:onClickUpRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpRight", pSender, event)
end

function MagicLuckDrawView_ui:onClickUpLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpLeft", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnAdNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdNormal", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnSenior1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSenior1", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnSenior10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSenior10", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnSeniorRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSeniorRewardPool", pSender, event)
end

function MagicLuckDrawView_ui:onClickInfo2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo2", pSender, event)
end

function MagicLuckDrawView_ui:onClickDownRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDownRight", pSender, event)
end

function MagicLuckDrawView_ui:onClickDownLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDownLeft", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnAdSenior(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdSenior", pSender, event)
end

function MagicLuckDrawView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return MagicLuckDrawView_ui

